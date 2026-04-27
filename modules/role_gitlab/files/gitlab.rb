external_url 'http://gitlab.local'

gitlab_rails['time_zone'] = 'Europe/London'

letsencrypt['enable'] = false
nginx['listen_port'] = 80
nginx['listen_https'] = false