class netplan (
  String $interface = 'enp1s0',
  String $address,
  String $gateway = '192.168.0.1',
  Array[String] $dns_servers = ['192.168.0.162', '1.1.1.1'],
  Array[String] $dns_search = ['lab'],

  String $filename = '/etc/netplan/99-puppet-static.yaml',
) {

  file { $filename:
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    content => epp('netplan/netplan.epp', {
      'interface'   => $interface,
      'address'     => $address,
      'gateway'     => $gateway,
      'dns_servers' => $dns_servers,
      'dns_search'  => $dns_search,
    }),
    notify  => Exec['netplan-apply'],
  }

  exec { 'netplan-apply':
    command     => '/usr/sbin/netplan apply',
    path        => ['/usr/sbin', '/usr/bin', '/sbin', '/bin'],
    refreshonly => true,
  }
}