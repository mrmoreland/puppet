class caddy (
  String $config_dir  = '/etc/caddy',
  String $snippet_dir = '/etc/caddy/conf.d',
) {

  package { 'caddy':
    ensure => installed,
  }

  file { $config_dir:
    ensure => directory,
    owner  => 'root',
    group  => 'root',
    mode   => '0755',
  }

  file { $snippet_dir:
    ensure  => directory,
    owner   => 'root',
    group   => 'root',
    mode    => '0755',
    require => File[$config_dir],
  }

  file { "${config_dir}/Caddyfile":
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    content => epp('caddy/Caddyfile.epp', {
      'snippet_dir' => $snippet_dir,
    }),
    require => [
      Package['caddy'],
      File[$snippet_dir],
    ],
    notify  => Service['caddy'],
  }

  service { 'caddy':
    ensure  => running,
    enable  => true,
    require => Package['caddy'],
  }
}