# These existing resources are owned by hollyfilms-v3.tfstate.
# Never destroy/recreate them from this root. Shared cluster services stay here.

removed {
  from = module.jellyfin
  lifecycle {
    destroy = false
  }
}

removed {
  from = module.prowlarr
  lifecycle {
    destroy = false
  }
}

removed {
  from = module.radarr
  lifecycle {
    destroy = false
  }
}

removed {
  from = module.sabnzbd
  lifecycle {
    destroy = false
  }
}

removed {
  from = module.seerr
  lifecycle {
    destroy = false
  }
}

removed {
  from = module.wizarr
  lifecycle {
    destroy = false
  }
}
