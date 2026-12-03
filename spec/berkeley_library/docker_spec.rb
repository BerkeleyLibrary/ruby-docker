require 'spec_helper'
require 'rails' # require Rails first to mimic load order
require 'fakefs/spec_helpers'
require 'berkeley_library/docker'

module BerkeleyLibrary
  describe Docker do
    describe '#running_in_container?' do
      include FakeFS::SpecHelpers

      around(:example) do |example|
        current_env = ENV.to_hash
        begin
          ENV.clear
          example.run
        ensure
          ENV.replace(current_env)
        end
      end

      it 'is true when /.dockerenv exists' do
        FileUtils.touch('/.dockerenv')
        expect(BerkeleyLibrary::Docker.running_in_container?).to be true
      end

      it 'is true when KUBERNETES_SERVICE_HOST is set' do
        ENV["KUBERNETES_SERVICE_HOST"] = "192.0.2.1"
        expect(BerkeleyLibrary::Docker.running_in_container?).to be true
      end

      it 'is true when /proc/1/cgroup is docker-like' do
        FileUtils.mkdir_p('/proc/1')
        File.write('/proc/1/cgroup', BerkeleyLibrary::Docker::DOCKERISH_CGROUP)
        expect(BerkeleyLibrary::Docker.running_in_container?).to be true
      end

      it 'is true when `container` is present in environment' do
        ENV['container'] = 'lxc-libvirt'
        expect(BerkeleyLibrary::Docker.running_in_container?).to be true
      end

      it 'is true when /run/.containerenv exists' do
        FileUtils.mkdir('/run')
        FileUtils.touch('/run/.containerenv')
        expect(BerkeleyLibrary::Docker.running_in_container?).to be true
      end

      it 'is true when /run/.containerenv exists' do
        FileUtils.mkdir_p('/var/run')
        FileUtils.touch('/var/run/.containerenv')
        expect(BerkeleyLibrary::Docker.running_in_container?).to be true
      end

      it 'is false when none of the conditions are true' do
        expect(BerkeleyLibrary::Docker.running_in_container?).to be false
      end
    end
  end
end
