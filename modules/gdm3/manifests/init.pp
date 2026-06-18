class gdm3 (
  String $desktop_package = 'ubuntu-desktop',
) {

  package { $desktop_package:
    ensure => installed,
  }

  package { 'gdm3':
    ensure  => installed,
    require => Package[$desktop_package],
  }

  service { 'gdm3':
    ensure    => running,
    enable    => true,
    require   => Package['gdm3'],
    subscribe => Package['gdm3'],
  }

  exec { 'set-default-graphical-target':
    command  => '/usr/bin/systemctl set-default graphical.target',
    unless   => '/usr/bin/systemctl get-default | /bin/grep -qx graphical.target',
    path     => ['/usr/bin', '/bin'],
    provider => shell,
    require  => Package[$desktop_package],
  }
}