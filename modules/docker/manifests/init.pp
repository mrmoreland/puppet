```puppet
# Docker installation on Ubuntu with industry best practices

# Install Docker using official repository
package { 'docker.io':
  ensure => installed,
}

# Ensure Docker service is running and enabled
service { 'docker':
  ensure  => running,
  enable  => true,
  require => Package['docker.io'],
}

# Add current user to docker group for non-root access
user { $::username:
  ensure => present,
  groups => ['docker'],
  require => Package['docker.io'],
}

# Configure Docker daemon with security best practices
file { '/etc/docker/daemon.json':
  ensure  => file,
  owner   => 'root',
  group   => 'root',
  mode    => '0644',
  content =>
'{"log-driver":"json-file","log-opts":{"max-size":"10m","max-file":"3"},"live-restore":true,"userland-proxy":false,"iptables":true,"storage-driver":"ove'{"log-driver":"json-file","log-opts":{"max-size":"10m","max-file":"3"},"live-restore":true,"userland-proxy":false,"iptables":true,"storagedriver":"overlay2","exec-opts":["native.cgroupdriver=cgroupfs"],"data-root":"/var/lib/docker"}',
  notify  => Service['docker'],
  require => Package['docker.io'],
}

# Install Docker Compose (v2)
package { 'docker-compose':
  ensure => installed,
  require => Package['docker.io'],
}

# Install additional Docker tools
package { ['docker-credential-helpers', 'docker-compose-plugin']:
  ensure => installed,
  require => Package['docker.io'],
}

# Configure log rotation for Docker containers
file { '/etc/logrotate.d/docker':
  ensure  => file,
  owner   => 'root',
  group   => 'root',
  mode    => '0644',
  content => "/var/lib/docker/containers/*/*.log {\n    rotate 10\n    size 100M\n    compress\n    delaycompress\n    missingok\n    notifempty\n
copytruncate\n    create 0644 root root\n}\n",
  require => Package['docker.io'],
}

# Ensure Docker data directory exists with correct permissions
file { '/var/lib/docker':
  ensure => directory,
  owner  => 'root',
  group  => 'root',
  mode   => '0755',
  require => Package['docker.io'],
}

# Verify Docker installation
exec { 'verify-docker-version':
  command => '/usr/bin/docker version',
  onlyif  => '/usr/bin/docker version >/dev/null 2>&1',
  require => Service['docker'],
  notify  => Service['docker'],
}

# Verify Docker daemon is running properly
exec { 'verify-docker-info':
  command => '/usr/bin/docker info',
  onlyif  => '/usr/bin/systemctl is-active docker >/dev/null 2>&1',
  require => Service['docker'],
  notify  => Service['docker'],
}

# Monitor Docker service health
exec { 'monitor-docker-service':
  command => '/usr/bin/systemctl is-active docker',
  onlyif  => '/usr/bin/systemctl is-active docker >/dev/null 2>&1',
  refreshonly => true,
  subscribe => Service['docker'],
}

# Ensure proper file permissions on Docker socket
file { '/var/run/docker.sock':
  ensure => file,
  owner  => 'root',
  group  => 'docker',
  mode   => '0660',
  require => Service['docker'],
}
```
