define caddy::proxy (
  String $site_name,
  String $upstream_host,
  Integer $upstream_port,
  Integer $listen_port = 80,
  String $snippet_dir = '/etc/caddy/conf.d',
) {

  include caddy

  file { "${snippet_dir}/${title}.caddy":
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    content => "${site_name}:${listen_port} {\n    reverse_proxy ${upstream_host}:${upstream_port}\n}\n",
    require => File[$snippet_dir],
    notify  => Service['caddy'],
  }
}