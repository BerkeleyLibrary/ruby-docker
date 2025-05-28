require 'spec_helper'
require 'rails' # require Rails first to mimic load order
require 'fakefs/spec_helpers'
require 'berkeley_library/docker'

module BerkeleyLibrary
  describe Docker do
    describe '#running_in_container?' do
      include FakeFS::SpecHelpers

      DOCKERISH_CGROUP = <<~EOL
        11:cpuacct,cpu:/docker/12345
        10:devices:/docker/12345
        9:hugetlb:/docker/12345
        8:freezer:/docker/12345
        7:blkio:/docker/12345
        6:net_prio,net_cls:/docker/12345
        5:memory:/docker/12345
        4:pids:/docker/12345
        3:perf_event:/docker/12345
        2:cpuset:/docker/12345
        1:name=systemd:/docker/12345
      EOL

      KUBEISH_CGROUP = <<~EOL
        11:perf_event:/kubepods.slice/kubepods-besteffort.slice/kubepods-besteffort-pod9a_bc_de_f0_12.slice/cri-containerd-12345.scope
        10:hugetlb:/kubepods.slice/kubepods-besteffort.slice/kubepods-besteffort-pod9a_bc_de_f0_12.slice/cri-containerd-12345.scope
        9:devices:/kubepods.slice/kubepods-besteffort.slice/kubepods-besteffort-pod9a_bc_de_f0_12.slice/cri-containerd-12345.scope
        8:net_cls,net_prio:/kubepods.slice/kubepods-besteffort.slice/kubepods-besteffort-pod9a_bc_de_f0_12.slice/cri-containerd-12345.scope
        7:blkio:/kubepods.slice/kubepods-besteffort.slice/kubepods-besteffort-pod9a_bc_de_f0_12.slice/cri-containerd-12345.scope
        6:cpu,cpuacct:/kubepods.slice/kubepods-besteffort.slice/kubepods-besteffort-pod9a_bc_de_f0_12.slice/cri-containerd-12345.scope
        5:pids:/kubepods.slice/kubepods-besteffort.slice/kubepods-besteffort-pod9a_bc_de_f0_12.slice/cri-containerd-12345.scope
        4:cpuset:/kubepods.slice/kubepods-besteffort.slice/kubepods-besteffort-pod9a_bc_de_f0_12.slice/cri-containerd-12345.scope
        3:freezer:/kubepods.slice/kubepods-besteffort.slice/kubepods-besteffort-pod9a_bc_de_f0_12.slice/cri-containerd-12345.scope
        2:memory:/kubepods.slice/kubepods-besteffort.slice/kubepods-besteffort-pod9a_bc_de_f0_12.slice/cri-containerd-12345.scope
        1:name=systemd:/kubepods.slice/kubepods-besteffort.slice/kubepods-besteffort-pod9a_bc_de_f0_12.slice/cri-containerd-12345.scope
      EOL

      TRADITIONAL_CGROUP = <<~EOL
        11:cpuacct,cpu:/
        10:devices:/
        9:hugetlb:/
        8:freezer:/
        7:blkio:/
        6:net_prio,net_cls:/
        5:memory:/
        4:pids:/
        3:perf_event:/
        2:cpuset:/
        1:name=systemd:/
      EOL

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

      it 'is true when /proc/1/cgroup is docker-like' do
        FileUtils.mkdir_p('/proc/1')
        File.write('/proc/1/cgroup', DOCKERISH_CGROUP)
        expect(BerkeleyLibrary::Docker.running_in_container?).to be true
      end

      it 'is true when /proc/1/cgroup is kube-like' do
        FileUtils.mkdir_p('/proc/1')
        File.write('/proc/1/cgroup', KUBEISH_CGROUP)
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

      it 'is false when /proc/1/cgroup is traditional' do
        FileUtils.mkdir_p('/proc/1')
        File.write('/proc/1/cgroup', TRADITIONAL_CGROUP)

        expect(BerkeleyLibrary::Docker.running_in_container?).to be false
      end

      it 'is false when none of the conditions are true' do
        expect(BerkeleyLibrary::Docker.running_in_container?).to be false
      end
    end
  end
end
