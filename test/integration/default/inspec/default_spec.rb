# InSpec test for recipe osl-nextcloud::default

# Openstack, Vagrant, and Dokken all have different php configurations
vagrant = inspec.file('/home/vagrant').exist?
docker = inspec.file('/.dockerenv').exist?
openstack = !vagrant and !docker

control 'osl_nextcloud' do
  def occ(cmd)
    "sudo -u apache php /var/www/nextcloud.example.com/nextcloud/occ #{cmd}"
  end

  describe php_config 'apc.enable_cli' do
    its('value') { should eq 1 }
  end

  describe php_config 'memory_limit' do
    its('value') { should eq '512M' }
  end

  describe php_config 'output_buffering' do
    its('value') { should eq 0 }
  end

  describe php_config 'post_max_size' do
    its('value') { should eq '1G' }
  end

  describe php_config 'upload_max_filesize' do
    its('value') { should eq '1G' }
  end

  describe package 'php-ldap' do
    it { should be_installed }
  end

  # The distributed cache is an osl-valkey instance, not the packaged server
  describe service 'valkey@nextcloud' do
    it { should be_enabled }
    it { should be_running }
  end

  describe command 'systemctl show -p Restart valkey@nextcloud.service' do
    its('stdout') { should eq "Restart=on-failure\n" }
  end

  describe port 6379 do
    it { should be_listening }
    its('addresses') { should eq ['127.0.0.1'] }
  end

  {
    'maxmemory' => '536870912',
    'maxmemory-policy' => 'allkeys-lru',
    'save' => '',
  }.each do |key, value|
    describe command "valkey-cli -p 6379 CONFIG GET #{key}" do
      its('stdout') { should eq "#{key}\n#{value}\n" }
    end
  end

  describe service 'httpd' do
    it { should be_enabled }
    it { should be_running }
  end

  describe directory '/var/www/nextcloud.example.com/data' do
    it { should exist }
    its('owner') { should eq 'apache' }
    its('group') { should eq 'apache' }
  end

  describe directory '/var/www/nextcloud.example.com/nextcloud/apps' do
    it { should exist }
    its('owner') { should eq 'apache' }
    its('group') { should eq 'apache' }
  end

  describe directory '/var/www/nextcloud.example.com/custom_apps' do
    it { should exist }
    its('owner') { should eq 'apache' }
    its('group') { should eq 'apache' }
  end

  # custom_apps must be reachable through the versioned-dir symlink so Apache can serve app assets
  describe directory '/var/www/nextcloud.example.com/nextcloud/custom_apps' do
    it { should exist }
  end

  describe command occ('config:system:get --output json apps_paths') do
    its('exit_status') { should eq 0 }
    its('stdout') { should match %r{nextcloud\.example\.com\\/nextcloud\\/apps} }
    its('stdout') { should match %r{nextcloud\.example\.com\\/custom_apps} }
  end

  describe file '/var/www/nextcloud.example.com/nextcloud/config/config.php' do
    it { should exist }
    its('mode') { should cmp '0640' }
    its('owner') { should eq 'apache' }
    its('group') { should eq 'apache' }
  end

  describe file '/var/www/nextcloud.example.com/config.php' do
    it { should exist }
    its('mode') { should cmp '0640' }
    its('owner') { should eq 'apache' }
    its('group') { should eq 'apache' }
  end

  describe host('localhost') do
    it { should be_reachable }
    it { should be_resolvable }
  end

  describe json({ command: occ('status --output json') }) do
    its('installed') { should cmp true }
    its('versionstring') { should match /^33\.[0-9]+\.[0-9]+/ }
  end

  describe command occ('check') do
    its('exit_status') { should eq 0 }
  end

  describe command occ('config:system:get --output json installed') do
    its('stdout') { should match /^true$/ }
  end

  # instanceid identifies the instance and is what migration "adopt existing" mode
  # preserves: when instance_id/password_salt/secret are supplied, the bootstrapped
  # config.php carries the imported instanceid and `occ config:system:get instanceid`
  # returns that exact value. This (fresh-install) suite supplies no identity, so it just
  # asserts an instanceid was established and is reported by occ.
  describe command occ('config:system:get instanceid') do
    its('exit_status') { should eq 0 }
    its('stdout') { should match /\S/ }
  end

  describe command occ('config:system:get --output json maintenance_window_start') do
    its('stdout') { should match /^1$/ }
  end

  describe command occ('config:system:get overwriteprotocol') do
    its('exit_status') { should eq 0 }
    its('stdout') { should match /^https$/ }
  end

  # Pretty URLs: RewriteBase drives the front-controller rewrite, and
  # maintenance:update:htaccess writes the front_controller_active marker into .htaccess.
  # --output json escapes the slash, so the value prints as "\/".
  describe command occ('config:system:get --output json htaccess.RewriteBase') do
    its('stdout') { should match %r{^"\\/"$} }
  end

  describe file('/var/www/nextcloud.example.com/nextcloud/.htaccess') do
    its('content') { should match /front_controller_active/ }
  end

  # index.php-less URLs resolve (200/30x, not 404); the login page is reachable without it.
  describe command('curl -k -s -o /dev/null -w "%{http_code}" -H "Host: nextcloud.example.com" http://127.0.0.1/login') do
    its('stdout') { should_not match /^404$/ }
  end

  # The legacy /index.php/ path still works too, so old links don't break.
  describe command('curl -k -s -o /dev/null -w "%{http_code}" -H "Host: nextcloud.example.com" http://127.0.0.1/index.php/login') do
    its('stdout') { should_not match /^404$/ }
  end

  # All configured trusted domains survive a single converge. The fresh install
  # writes localhost at index 0 and cloud.example.com sorts before it, so
  # set-by-index overwrites the installer's entry mid-run — the converge-time
  # guards must re-add localhost in the same run (the provisioner's second cinc
  # run enforces idempotency on top of this).
  describe command occ('config:system:get trusted_domains') do
    its('stdout') { should eq "cloud.example.com\nlocalhost\nnextcloud.example.com\n" }
  end

  describe command occ('config:system:get --output json default_timezone') do
    its('stdout') { should match /^\"UTC\"\n$/ }
  end

  describe json({ command: occ('config:system:get --output json redis') }) do
    its('host') { should cmp '127.0.0.1' }
    its('port') { should cmp '6379' }
  end

  describe json({ command: occ('app:list --output json') }) do
    its('enabled') { should include 'forms' }
    its('enabled') { should include 'user_ldap' }
    its('enabled') { should_not include 'weather_status' }
    its('disabled') { should include 'weather_status' }
  end

  describe command occ('setupchecks --output json | jq \'.. | objects | select(.severity == "error") | .severity\'') do
    its('exit_status') { should eq 0 }
    its('stdout') { should eq '' }
    its('stderr') { should eq '' }
  end

  # PHP attributes are different for Docker instances
  describe file('/etc/php-fpm.d/nextcloud.conf') do
    its('content') { should match /^pm.max_children = 43$/ }
    its('content') { should match /^pm.start_servers = 10$/ }
    its('content') { should match /^pm.min_spare_servers = 10$/ }
    its('content') { should match /^pm.max_spare_servers = 32$/ }
  end if openstack

  describe file('/etc/php-fpm.d/nextcloud.conf') do
    its('content') { should match /^pm.max_children = 10$/ }
    its('content') { should match /^pm.start_servers = 2$/ }
    its('content') { should match /^pm.min_spare_servers = 2$/ }
    its('content') { should match /^pm.max_spare_servers = 7$/ }
  end if vagrant

  describe file('/etc/php-fpm.d/nextcloud.conf') do
    its('content') { should match /^pm.max_children = 255$/ }
    its('content') { should match /^pm.start_servers = 63$/ }
    its('content') { should match /^pm.min_spare_servers = 63$/ }
    its('content') { should match /^pm.max_spare_servers = 191$/ }
  end if docker

  describe file('/etc/systemd/system/php-fpm.service.d/php-web-ini.conf') do
    its('content') { should match %r{^Environment = PHP_INI_SCAN_DIR=:/etc/php-web\.d$} }
  end

  describe command('systemctl show -p Environment php-fpm.service') do
    its('stdout') { should match %r{PHP_INI_SCAN_DIR=:/etc/php-web\.d} }
  end

  # A start after the drop-in landed means the running master read it; php-fpm hides its /proc environ
  describe command('test $(date -d "$(systemctl show -p ExecMainStartTimestamp --value php-fpm.service)" +%s) ' \
                   '-ge $(stat -c %Y /etc/systemd/system/php-fpm.service.d/php-web-ini.conf)') do
    its('exit_status') { should eq 0 }
  end

  describe http('http://localhost') do
    its('status') { should eq 200 }
    its('headers.Content-Type') { should match 'text/html' }
  end

  describe http('http://localhost', headers: { 'host' => 'nextcloud.example.com' }) do
    its('status') { should eq 302 }
    its('headers.Content-Type') { should match 'text/html' }
    # Pretty URLs: the redirect drops /index.php/. behind_loadbalancer pins the scheme to
    # https even though kitchen is reached over http.
    its('headers.Location') { should match 'https://nextcloud.example.com/login' }
  end

  # The page loads above go through Nextcloud's distributed cache, so it can't be empty
  describe command 'valkey-cli -p 6379 DBSIZE' do
    its('stdout.to_i') { should be > 0 }
  end
end

control 'osl_nextcloud_selinux' do
  only_if('SELinux is disabled') { command('getenforce').stdout.strip != 'Disabled' }

  nc = '/var/www/nextcloud.example.com'
  # Version-independent rules: any version resolves to the writable type
  %w(config/config.php apps/files/appinfo/info.xml .htaccess .user.ini).each do |f|
    describe command "matchpathcon #{nc}/nextcloud-99.0.0/#{f}" do
      its('stdout') { should match(/httpd_sys_rw_content_t/) }
    end
  end

  describe command "matchpathcon #{nc}/data/example.txt" do
    its('stdout') { should match(/httpd_sys_rw_content_t/) }
  end

  # The nextcloud symlink and the rest of the tree keep the read-only type
  describe command "matchpathcon #{nc}/nextcloud" do
    its('stdout') { should match(/httpd_sys_content_t/) }
  end

  describe command "matchpathcon #{nc}/nextcloud-99.0.0/index.php" do
    its('stdout') { should match(/httpd_sys_content_t/) }
  end
end
