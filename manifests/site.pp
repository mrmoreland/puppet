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

node 'docker.lab' {
  include common
  include role_docker
  include docker_netbox
  class { 'netplan':
    address   => '192.168.0.164/24',
  }
}

node default {
  include common
  notify { "Puppet is working I think.": }
}