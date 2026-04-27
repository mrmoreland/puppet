node 'dns.local' {
  include common
  include role_dns
  class { 'netplan':
    address   => '192.168.0.150/24',
  }
}

node 'gitlab.local', 'gitlab' {
  include common
  include role_gitlab
}

node default {
  include common
  notify { "Puppet is working I think.": }
}