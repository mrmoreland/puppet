class role_gitlab {

  package { ['ca-certificates', 'tzdata', 'perl', 'openssh-server']:
    ensure => present,
  }

  file { '/etc/apt/keyrings':
    ensure => directory,
    owner  => 'root',
    group  => 'root',
    mode   => '0755',
  }

  exec { 'download_gitlab_repo_key':
    command => '/usr/bin/curl --fail --silent --show-error --location --output /etc/apt/keyrings/gitlab-keyring.asc https://packages.gitlab.com/gpgkey/gpg.key',
    creates => '/etc/apt/keyrings/gitlab-keyring.asc',
    require => [
      File['/etc/apt/keyrings'],
      Package['curl'],
    ],
  }

  file { '/etc/apt/sources.list.d/gitlab_gitlab-ce.list':
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    content => "deb [signed-by=/etc/apt/keyrings/gitlab-keyring.asc] https://packages.gitlab.com/gitlab/gitlab-ce/ubuntu noble main\n",
    require => Exec['download_gitlab_repo_key'],
    notify  => Exec['apt_update_gitlab'],
  }

  exec { 'apt_update_gitlab':
    command     => '/usr/bin/apt-get update',
    refreshonly => true,
  }

  package { 'gitlab-ce':
    ensure  => present,
    require => Exec['apt_update_gitlab'],
  }

  file { '/etc/gitlab/gitlab.rb':
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0600',
    source  => 'puppet:///modules/role_gitlab/gitlab.rb',
    require => Package['gitlab-ce'],
    notify  => Exec['gitlab_reconfigure'],
  }

  exec { 'gitlab_reconfigure':
    command     => '/usr/bin/gitlab-ctl reconfigure',
    refreshonly => true,
  }

  service { 'gitlab-runsvdir':
    ensure  => running,
    enable  => true,
    require => Package['gitlab-ce'],
  }
}