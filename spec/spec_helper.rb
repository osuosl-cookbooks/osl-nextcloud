require 'chefspec'
require 'chefspec/berkshelf'

Dir['libraries/*.rb'].each { |f| require File.expand_path(f) }

ALMA_9 = {
  platform: 'almalinux',
  version: '9',
}.freeze

ALMA_10 = {
  platform: 'almalinux',
  version: '10',
}.freeze

ALL_PLATFORMS = [
  ALMA_9,
  ALMA_10,
].freeze

RSpec.configure do |config|
  config.log_level = :warn
end

def nextcloud_fcontext_specs(nc)
  vre = "#{nc}/nextcloud-[0-9.]+"
  [
    "#{nc}/data(/.*)?",
    "#{nc}/custom_apps(/.*)?",
    "#{vre}/config(/.*)?",
    "#{vre}/apps(/.*)?",
    "#{vre}/.htaccess",
    "#{vre}/.user.ini",
    "#{vre}/3rdparty/aws/aws-sdk-php/src/data/logs(/.*)?",
  ]
end

# Stubs the shell_outs behind the fcontext guards: SELinux mode and the registered rules
def stub_nextcloud_selinux(nc, mode: 'Permissive', registered: false)
  listing = registered ? nextcloud_fcontext_specs(nc).map { |s| "#{s}  all files  system_u:object_r:httpd_sys_rw_content_t:s0 \n" }.join : ''
  nextcloud_fcontext_specs(nc).each do |spec|
    stubs_for_resource("execute[nextcloud: fcontext #{spec}]") do |resource|
      allow(resource).to receive_shell_out('getenforce').and_return(double(stdout: "#{mode}\n"))
      allow(resource).to receive_shell_out('semanage fcontext -l -C -n').and_return(double(stdout: listing))
    end
  end
end
