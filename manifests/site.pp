node 'dns.local' {
  include common
  include role_dns
}

node 'gitlab.local', 'gitlab' {
  include common
  include role_gitlab
}

node default {
  include common
  notify { "Puppet is working I think.": }
}