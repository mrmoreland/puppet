node 'puppet.local' {
  include common
  include role_gitlab
  class { 'netplan':
    address   => '192.168.0.160/24',
  }
}

node 'gitlab.local', 'gitlab' {
  include common
  include role_gitlab
  class { 'netplan':
    address   => '192.168.0.161/24',
  }
}

node 'dns.local' {
  include common
  include role_dns
  class { 'netplan':
    address   => '192.168.0.162/24',
  }
}

node default {
  include common
  notify { "Puppet is working I think.": }
}