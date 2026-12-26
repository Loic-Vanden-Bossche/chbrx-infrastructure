"""Isolated SMTP sink and clients. No external delivery or real credentials."""
import base64
import concurrent.futures
import smtplib
import socket
import ssl
import time
from email.parser import BytesParser

host = "postfix.chbrx-smtp.svc.cluster.local"
senders = [f"noreply@{name}.chbrx.com" for name in
           ("hollybike", "hollyfilms", "hollygaming", "hollyweather")]
recipient = "test@example.invalid"


def receive(listener, tls):
    delivered = set()
    deferred = False
    while len(delivered) < len(senders):
        sock, _ = listener.accept()
        sock.settimeout(8)
        sock.sendall(b"220 fixture ESMTP\r\n")
        stream = sock.makefile("rb")
        authenticated = False
        while line := stream.readline():
            verb = line.split()[0].upper()
            reply = b"250 OK"
            if verb == b"EHLO":
                reply = b"250-fixture\r\n250 AUTH PLAIN" if isinstance(sock, ssl.SSLSocket) else b"250-fixture\r\n250 STARTTLS"
            elif verb == b"STARTTLS":
                sock.sendall(b"220 Begin TLS\r\n")
                stream.close()
                sock = tls.wrap_socket(sock, server_side=True)
                stream = sock.makefile("rb")
                continue
            elif verb == b"AUTH":
                assert isinstance(sock, ssl.SSLSocket)
                assert base64.b64decode(line.split()[2]).endswith(b"\0fixture\0local-only")
                authenticated = True
                reply = b"235 Authenticated"
            elif verb == b"MAIL":
                assert authenticated
                sender = line.split(b"<")[1].split(b">")[0].decode()
                assert sender in senders
            elif verb == b"RCPT":
                assert recipient.encode() in line
            elif verb == b"DATA":
                sock.sendall(b"354 Go\r\n")
                content = bytearray()
                while chunk := stream.readline():
                    if chunk == b".\r\n":
                        break
                    content.extend(chunk)
                else:
                    raise RuntimeError("Unexpected EOF during DATA")
                message = BytesParser().parsebytes(content)
                assert message.get_all("From") == [sender]
                assert message["Subject"] == sender
                if sender == senders[0] and not deferred:
                    deferred = True
                    reply = b"451 Temporary failure"
                else:
                    delivered.add(sender)
            elif verb == b"QUIT":
                sock.sendall(b"221 Bye\r\n")
                break
            sock.sendall(reply + b"\r\n")
        stream.close()
        sock.close()
    assert deferred
    return delivered


def main():
    with socket.socket() as upstream, concurrent.futures.ThreadPoolExecutor(1) as pool:
        upstream.settimeout(20)
        upstream.bind(("0.0.0.0", 587))
        upstream.listen()
        for attempt in range(60):
            try:
                with socket.create_connection((host, 2525), timeout=1):
                    break
            except OSError:
                time.sleep(0.5)
        else:
            raise TimeoutError("Postfix did not start")
        tls = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
        tls.load_cert_chain("/fixture/cert.pem", "/fixture/key.pem")
        sink = pool.submit(receive, upstream, tls)
        client = ssl.create_default_context(cafile="/fixture/cert.pem")
        for idx, sender in enumerate(senders):
            with smtplib.SMTP(host, 2525 + idx, timeout=6) as smtp:
                smtp.ehlo()
                assert smtp.mail(sender)[0] == 530
                smtp.starttls(context=client)
                smtp.ehlo()
                for bad in [senders[idx - 1], "stranger@example.org", ""]:
                    code = smtp.mail(bad)[0]
                    if code == 250:
                        code = smtp.rcpt(recipient)[0]
                    assert 500 <= code < 600, (bad, code)
                    smtp.rset()
                smtp.sendmail(sender, recipient, f"From: other@example.org\r\nSubject: {sender}\r\n\r\nlocal test")
                print("STARTTLS and sender checks passed", idx + 2525)
        assert sink.result() == set(senders)
        print("Four deliveries over authenticated, verified TLS")


main()
