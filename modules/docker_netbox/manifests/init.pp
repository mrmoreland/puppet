class docker_netbox (
  String $install_dir = '/opt/netbox-docker',
  String $listen_port = '8000',
) {

  package { 'git':
    ensure => installed,
  }

  file { $install_dir:
    ensure => directory,
    owner  => 'root',
    group  => 'root',
    mode   => '0755',
  }

  exec { 'clone-netbox-docker':
    command => "/usr/bin/git clone -b release https://github.com/netbox-community/netbox-docker.git ${install_dir}",
    creates => "${install_dir}/.git",
    require => [
      Package['git'],
      File[$install_dir],
    ],
  }

  file { "${install_dir}/docker-compose.override.yml":
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    require => Exec['clone-netbox-docker'],
    content => @("EOF")
services:
  netbox:
    ports:
      - "${listen_port}:8080"
EOF
  }

  exec { 'pull-netbox-containers':
    command     => '/usr/bin/docker compose pull',
    cwd         => $install_dir,
    refreshonly => true,
    subscribe   => [
      Exec['clone-netbox-docker'],
      File["${install_dir}/docker-compose.override.yml"],
    ],
    require     => File["${install_dir}/docker-compose.override.yml"],
  }

  file { '/etc/systemd/system/netbox-docker.service':
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    require => File["${install_dir}/docker-compose.override.yml"],
    content => @("EOF")
[Unit]
Description=NetBox Docker Compose
Requires=docker.service
After=docker.service

[Service]
Type=oneshot
WorkingDirectory=${install_dir}
ExecStart=/usr/bin/docker compose up -d
ExecStop=/usr/bin/docker compose down
RemainAfterExit=yes
TimeoutStartSec=0

[Install]
WantedBy=multi-user.target
EOF
  }

  exec { 'systemd-reload-netbox':
    command     => '/usr/bin/systemctl daemon-reload',
    refreshonly => true,
    subscribe   => File['/etc/systemd/system/netbox-docker.service'],
  }

  service { 'netbox-docker':
    ensure    => running,
    enable    => true,
    require   => [
      File['/etc/systemd/system/netbox-docker.service'],
      Exec['systemd-reload-netbox'],
    ],
    subscribe => File["${install_dir}/docker-compose.override.yml"],
  }
}