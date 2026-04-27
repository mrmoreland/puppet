class common {

  package { [
    'curl',
    'git',
    'wget',
    'nano',
    'qemu-guest-agent'
  ]:
    ensure => present,
  }

  service { 'qemu-guest-agent':
    ensure => running,
    enable => true,
  }

}