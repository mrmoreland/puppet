class role_docker {

  package { [
    'docker-ce',
    'docker-ce-cli',
    'containerd.io',
    'docker-buildx-plugin',
    'docker-compose-plugin',
  ]:
    ensure => purged,
    before => Package['docker.io'],
  }

  package { 'docker.io':
    ensure => installed,
  }

  package { 'docker-compose-v2':
    ensure  => installed,
    require => Package['docker.io'],
  }

  package { 'caddy':
    ensure => installed,
  }

  service { 'caddy':
    ensure  => running,
    enable  => true,
    require => Package['caddy'],
  }

  service { 'docker':
    ensure  => running,
    enable  => true,
    require => Package['docker.io'],
  }

  file { '/etc/logrotate.d/docker':
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    content => @("EOF")
/var/lib/docker/containers/*/*.log {
    rotate 10
    size 100M
    compress
    delaycompress
    missingok
    notifempty
    copytruncate
    create 0644 root root
}
EOF
  }

  file { '/var/lib/docker':
    ensure  => directory,
    owner   => 'root',
    group   => 'root',
    mode    => '0755',
    require => Package['docker.io'],
  }
}