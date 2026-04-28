class docker {
  class { 'docker':
    ensure         => 'present',
    manage_service => true,
    service_state  => 'running',
    service_enable => true,
  }
}