require 'berkeley_library/docker/logging'
require 'berkeley_library/docker/module_info'
require 'berkeley_library/docker/secret'
require 'berkeley_library/docker/railtie' if defined?(Rails::Railtie)

module BerkeleyLibrary
  module Docker
    DOCKERISH_CGROUP = '0::/'
    
    class << self
      def running_in_container?
        File.exist?('/.dockerenv') || env_is_k8sish? || containerenv_exists? || container_in_env? || init_cgroup_is_dockerish?
      end

      private

      def init_cgroup_is_dockerish?
        begin
          File.readlines('/proc/1/cgroup', chomp: true).include?(DOCKERISH_CGROUP)
        rescue
          false
        end
      end

      def env_is_k8sish?
        ENV.fetch('KUBERNETES_SERVICE_HOST', '') != ''
      end

      def containerenv_exists?
        File.exist?('/run/.containerenv') || File.exist?('/var/run/.containerenv')
      end

      def container_in_env?
        ENV.fetch('container', '') != ''
      end
    end
  end
end
