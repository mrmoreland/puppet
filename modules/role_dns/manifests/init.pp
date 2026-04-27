class role_dns (
  Array[String] $listen_on     = ['127.0.0.1'],
  Array[String] $allow_clients = ['localhost'],
  Array[String] $forwarders    = [],
  Hash          $zones         = {},
  String        $service_name  = 'named',
) {

  package { ['bind9', 'dnsutils', 'bind9-utils']:
    ensure => installed,
  }

  file { '/etc/bind/zones':
    ensure  => directory,
    owner   => 'root',
    group   => 'bind',
    mode    => '0755',
    require => Package['bind9'],
    require => Package['bind9-utils'],
  }

  file { '/etc/bind/named.conf.options':
    ensure       => file,
    owner        => 'root',
    group        => 'bind',
    mode         => '0644',
    content      => epp('role_dns/named.conf.options.epp', {
      'listen_on'     => $listen_on,
      'allow_clients' => $allow_clients,
      'forwarders'    => $forwarders,
    }),
    validate_cmd => '/usr/sbin/named-checkconf %',
    require      => Package['bind9'],
    require      => Package['bind9-utils'],
  }

  file { '/etc/bind/named.conf.local':
    ensure       => file,
    owner        => 'root',
    group        => 'bind',
    mode         => '0644',
    content      => epp('role_dns/named.conf.local.epp', {
      'zones' => $zones,
    }),
    validate_cmd => '/usr/sbin/named-checkconf %',
    require      => Package['bind9'],
    require      => Package['bind9-utils'],
  }

  $zones.each |String $zone_name, Hash $zone| {
    file { "/etc/bind/zones/db.${zone_name}":
      ensure       => file,
      owner        => 'root',
      group        => 'bind',
      mode         => '0644',
      content      => epp('role_dns/db.zone.epp', {
        'zone_name' => $zone_name,
        'zone'      => $zone,
      }),
      validate_cmd => "/usr/sbin/named-checkzone ${zone_name} %",
      require      => File['/etc/bind/zones'],
      tag          => 'bind9_zone_file',
    }
  }

  exec { 'bind9-checkconf':
    command     => '/usr/sbin/named-checkconf -z /etc/bind/named.conf',
    refreshonly => true,
    require     => [
      Package['bind9'],
      Package['bind9-utils'],
      File['/etc/bind/named.conf.options'],
      File['/etc/bind/named.conf.local'],
    ],
  }

  service { $service_name:
    ensure  => running,
    enable  => true,
    require => [
      Package['bind9'],
      Package['bind9-utils'],
      File['/etc/bind/named.conf.options'],
      File['/etc/bind/named.conf.local'],
    ],
  }

  File['/etc/bind/named.conf.options'] ~> Exec['bind9-checkconf']
  File['/etc/bind/named.conf.local'] ~> Exec['bind9-checkconf']
  File <| tag == 'bind9_zone_file' |> ~> Exec['bind9-checkconf']
  Exec['bind9-checkconf'] ~> Service[$service_name]
}