class netplan (
  String $interface,
  String $address,
  String $gateway,
  Array[String] $dns_servers = ['192.168.0.150', '8.8.8.8'],
  String $filename = '/etc/netplan/99-puppet-static.yaml',
) {

  file { $filename:
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    content => epp('netplan_static/netplan_static.epp', {
      'interface'   => $interface,
      'address'     => $address,
      'gateway'     => $gateway,
      'dns_servers' => $dns_servers,
    }),
    notify  => Exec['netplan-apply'],
  }

  exec { 'netplan-apply':
    command     => '/usr/sbin/netplan apply',
    path        => ['/usr/sbin', '/usr/bin', '/sbin', '/bin'],
    refreshonly => true,
  }
}