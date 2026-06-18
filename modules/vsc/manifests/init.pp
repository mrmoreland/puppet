class vscode (
  String $package_name = 'code',
) {

  package { ['wget', 'gpg']:
    ensure => installed,
  }

  file { '/usr/share/keyrings':
    ensure => directory,
    owner  => 'root',
    group  => 'root',
    mode   => '0755',
  }

  exec { 'install-microsoft-vscode-key':
    command => '/usr/bin/wget -qO- https://packages.microsoft.com/keys/microsoft.asc | /usr/bin/gpg --dearmor -o /usr/share/keyrings/microsoft.gpg',
    creates => '/usr/share/keyrings/microsoft.gpg',
    path    => ['/usr/bin', '/bin'],
    require => [
      Package['wget'],
      Package['gpg'],
      File['/usr/share/keyrings'],
    ],
  }

  file { '/etc/apt/sources.list.d/vscode.sources':
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    content => @("EOF"),
      Types: deb
      URIs: https://packages.microsoft.com/repos/code
      Suites: stable
      Components: main
      Architectures: amd64,arm64,armhf
      Signed-By: /usr/share/keyrings/microsoft.gpg
      | EOF
    require => Exec['install-microsoft-vscode-key'],
    notify  => Exec['apt-update-vscode'],
  }

  exec { 'apt-update-vscode':
    command     => '/usr/bin/apt-get update',
    refreshonly => true,
    path        => ['/usr/bin', '/bin'],
  }

  package { $package_name:
    ensure  => installed,
    require => [
      File['/etc/apt/sources.list.d/vscode.sources'],
      Exec['apt-update-vscode'],
    ],
  }
}