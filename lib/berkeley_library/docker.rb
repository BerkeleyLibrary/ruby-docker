require 'berkeley_library/docker/logging'
require 'berkeley_library/docker/module_info'
require 'berkeley_library/docker/secret'
require 'berkeley_library/docker/railtie' if defined?(Rails::Railtie)

module BerkeleyLibrary
  module Docker
    DOCKERISH_CGROUP = '0::/'
    
    CONTAINER_ENV_FILES = %w[/.dockerenv /run/.containerenv /var/run/.containerenv]
    
    class << self
      def running_in_container?
        containerenv_exists? || env_is_k8sish? || container_in_env? || init_cgroup_is_dockerish?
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
        CONTAINER_ENV_FILES.any? { |f| File.exist?(f) }
      end

      def container_in_env?
        ENV.fetch('container', '') != ''
      end
    end
  end
end
