file { '/opt/autoops':
  ensure => directory,
  owner  => 'nksir',
  group  => 'nksir',
  mode   => '0755',
}

file { '/opt/autoops/managed-by-puppet.txt':
  ensure  => file,
  content => "This file is managed by Puppet.\nProject: AutoOps\n",
  owner   => 'nksir',
  group   => 'nksir',
  mode    => '0644',
  require => File['/opt/autoops'],
}
