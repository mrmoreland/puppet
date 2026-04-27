node 'testvm.local', 'testvm2.local' {
  include common
}

node 'gitlab.local', 'gitlab' {
  include common
  include role_gitlab
}


node default {
  include common
  notify { "Puppet is working I think.": }
}