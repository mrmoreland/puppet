node 'puppet.lab' {
  include common
  class { 'netplan':
    address   => '192.168.0.146/24',
  }
}

node 'gitlab.lab', 'gitlab' {
  include common
  include role_gitlab
  class { 'netplan':
    address   => '192.168.0.161/24',
  }
}

node 'dns.lab' {
  include common
  include role_dns
  class { 'netplan':
    address   => '192.168.0.162/24',
  }
}

node 'devo.lab' {
  include common
  include gdm3
  include vscode
  class { 'netplan':
    address   => '192.168.0.165/24',
  }
}

node 'docker.lab' {
  include common
  include caddy
  include role_docker
  include docker_netbox
  include docker_opencti
  
  caddy::proxy { 'netbox':
    site_name     => 'netbox.lab',
    upstream_host => '127.0.0.1',
    upstream_port => 8000,
  }
  caddy::proxy { 'opencti':
    site_name     => 'opencti.lab',
    upstream_host => '127.0.0.1',
    upstream_port => 8010,
  }

  class { 'netplan':
    address   => '192.168.0.164/24',
  }
}

node default {
  include common
  notify { "Puppet is working I think.": }
}