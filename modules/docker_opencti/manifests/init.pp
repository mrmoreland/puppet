class docker_opencti (
  String  $install_dir         = '/opt/opencti-docker',
  String  $opencti_host        = 'opencti.lab',
  Integer $listen_port         = 8010,
  String  $external_scheme     = 'http',
  String  $admin_email         = 'admin@opencti.io',
  String  $admin_password      = 'gobble',
  String  $smtp_hostname       = 'localhost',
  String  $elastic_memory_size = '4G',
) {

  include docker

  package { ['git', 'openssl']:
    ensure => installed,
  }

  file { $install_dir:
    ensure => directory,
    owner  => 'root',
    group  => 'root',
    mode   => '0755',
  }

  exec { 'clone-opencti-docker':
    command => "/usr/bin/git clone https://github.com/OpenCTI-Platform/docker.git ${install_dir}",
    creates => "${install_dir}/.git",
    require => [
      Package['git'],
      File[$install_dir],
    ],
  }

  file { "${install_dir}/generate-env.sh":
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0700',
    content => epp('docker_opencti/generate-env.sh.epp', {
      'install_dir'          => $install_dir,
      'opencti_host'         => $opencti_host,
      'listen_port'          => $listen_port,
      'external_scheme'      => $external_scheme,
      'admin_email'          => $admin_email,
      'admin_password'       => $admin_password,
      'smtp_hostname'        => $smtp_hostname,
      'elastic_memory_size'  => $elastic_memory_size,
    }),
    require => Exec['clone-opencti-docker'],
  }

  exec { 'generate-opencti-env':
    command => "${install_dir}/generate-env.sh",
    creates => "${install_dir}/.env",
    require => [
      File["${install_dir}/generate-env.sh"],
      Package['openssl'],
    ],
  }

  file { '/etc/sysctl.d/99-opencti.conf':
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    content => "vm.max_map_count = 1048575\n",
  }

  exec { 'set-opencti-vm-max-map-count':
    command => '/usr/sbin/sysctl -w vm.max_map_count=1048575',
    unless  => '/bin/sh -c "test $(cat /proc/sys/vm/max_map_count) -ge 1048575"',
    require => File['/etc/sysctl.d/99-opencti.conf'],
  }

  file { '/etc/systemd/system/opencti-docker.service':
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    content => epp('opencti/opencti-docker.service.epp', {
      'install_dir' => $install_dir,
    }),
    require => Exec['generate-opencti-env'],
    notify  => Exec['systemd-reload-opencti'],
  }

  exec { 'systemd-reload-opencti':
    command     => '/usr/bin/systemctl daemon-reload',
    refreshonly => true,
  }

  exec { 'pull-opencti-containers':
    command     => '/usr/bin/docker compose pull',
    cwd         => $install_dir,
    refreshonly => true,
    subscribe   => Exec['generate-opencti-env'],
    require     => [
      Exec['generate-opencti-env'],
      Service['docker'],
    ],
  }

  service { 'opencti-docker':
    ensure  => running,
    enable  => true,
    require => [
      File['/etc/systemd/system/opencti-docker.service'],
      Exec['systemd-reload-opencti'],
      Exec['set-opencti-vm-max-map-count'],
      Exec['pull-opencti-containers'],
      Service['docker'],
    ],
  }
}