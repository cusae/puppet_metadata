require 'spec_helper'

describe PuppetMetadata::GithubActions do
  subject { described_class.new(PuppetMetadata::Metadata.new(JSON.parse(JSON.dump(metadata))), options) }

  let(:at) { Date.new(2020, 1, 1) }
  let(:minimum_major_puppet_version) { nil }
  let(:options) do
    {
      minimum_major_puppet_version: minimum_major_puppet_version,
    }
  end
  let(:metadata) do
    {
      author: 'federation',
      license: 'MIT',
      name: 'federation-voyager',
      version: '1.0.0',
      dependencies: [],
      summary: 'USS Voyager',
      source: 'https://example.com/federation/voyager',
      requirements: [
        {
          name: 'puppet',
          version_requirement: '>= 8.0.0 < 9.0.0',
        },
        {
          name: 'openvox',
          version_requirement: '>= 8.0.0 < 10.0.0',
        },
      ],
      operatingsystem_support: [
        {
          operatingsystem: 'Archlinux',
        },
        {
          operatingsystem: 'CentOS',
          operatingsystemrelease: %w[9 10],
        },
        {
          operatingsystem: 'Debian',
          operatingsystemrelease: %w[12 13],
        },
        {
          operatingsystem: 'Fedora',
          operatingsystemrelease: %w[44],
        },
      ],
    }
  end

  # rubocop:disable Layout/LineLength,RSpec/ExampleLength
  describe 'outputs' do
    subject { super().outputs(at) }

    it { is_expected.to be_an_instance_of(Hash) }
    it { expect(subject.keys).to contain_exactly(:puppet_unit_test_matrix, :puppet_beaker_test_matrix) }

    describe 'puppet_unit_test_matrix' do
      subject { super()[:puppet_unit_test_matrix] }

      it { is_expected.to be_an_instance_of(Array) }

      it 'is expected to contain major versions 8 and 9' do
        expect(subject).to contain_exactly(
          { puppet: 9, ruby: '4.0' },
          { puppet: 8, ruby: '3.2' },
        )
      end

      context 'when minimum_major_puppet_version is set to 9' do
        let(:minimum_major_puppet_version) { '9' }

        it 'is expected to contain major version 9' do
          expect(subject).to contain_exactly(
            { puppet: 9, ruby: '4.0' },
          )
        end
      end
    end

    describe 'puppet_beaker_test_matrix' do
      subject { super()[:puppet_beaker_test_matrix] }

      it { is_expected.to be_an_instance_of(Array) }

      it 'is expected to contain supported os / puppet version combinations' do
        expect(subject).to contain_exactly(
          { name: 'Distro Puppet - Archlinux rolling', env: { 'BEAKER_PUPPET_COLLECTION' => 'none', 'BEAKER_SETFILE' => 'archlinuxrolling-64' } },
          { name: 'OpenVox 9 - CentOS 9', env: { 'BEAKER_PUPPET_COLLECTION' => 'openvox9', 'BEAKER_SETFILE' => 'centos9-64{hostname=centos9-64-openvox9}' } },
          { name: 'OpenVox 8 - CentOS 9', env: { 'BEAKER_PUPPET_COLLECTION' => 'openvox8', 'BEAKER_SETFILE' => 'centos9-64{hostname=centos9-64-openvox8}' } },
          { name: 'Puppet 8 - CentOS 9', env: { 'BEAKER_PUPPET_COLLECTION' => 'puppet8', 'BEAKER_SETFILE' => 'centos9-64{hostname=centos9-64-puppet8}' } },
          { name: 'OpenVox 9 - CentOS 10', env: { 'BEAKER_PUPPET_COLLECTION' => 'openvox9', 'BEAKER_SETFILE' => 'centos10-64{hostname=centos10-64-openvox9}' } },
          { name: 'OpenVox 8 - CentOS 10', env: { 'BEAKER_PUPPET_COLLECTION' => 'openvox8', 'BEAKER_SETFILE' => 'centos10-64{hostname=centos10-64-openvox8}' } },
          { name: 'OpenVox 9 - Debian 12', env: { 'BEAKER_PUPPET_COLLECTION' => 'openvox9', 'BEAKER_SETFILE' => 'debian12-64{hostname=debian12-64-openvox9}' } },
          { name: 'OpenVox 8 - Debian 12', env: { 'BEAKER_PUPPET_COLLECTION' => 'openvox8', 'BEAKER_SETFILE' => 'debian12-64{hostname=debian12-64-openvox8}' } },
          { name: 'Puppet 8 - Debian 12', env: { 'BEAKER_PUPPET_COLLECTION' => 'puppet8', 'BEAKER_SETFILE' => 'debian12-64{hostname=debian12-64-puppet8}' } },
          { name: 'OpenVox 9 - Debian 13', env: { 'BEAKER_PUPPET_COLLECTION' => 'openvox9', 'BEAKER_SETFILE' => 'debian13-64{hostname=debian13-64-openvox9}' } },
          { name: 'OpenVox 8 - Debian 13', env: { 'BEAKER_PUPPET_COLLECTION' => 'openvox8', 'BEAKER_SETFILE' => 'debian13-64{hostname=debian13-64-openvox8}' } },
          { name: 'OpenVox 9 - Fedora 44', env: { 'BEAKER_PUPPET_COLLECTION' => 'openvox9', 'BEAKER_SETFILE' => 'fedora44-64{hostname=fedora44-64-openvox9}' } },
          { name: 'OpenVox 8 - Fedora 44', env: { 'BEAKER_PUPPET_COLLECTION' => 'openvox8', 'BEAKER_SETFILE' => 'fedora44-64{hostname=fedora44-64-openvox8}' } },
        )
      end

      context 'with beaker_facter option' do
        let(:options) { super().merge(beaker_facter: ['pulpcore_version', 'Pulp', %w[2 3]]) }

        it 'is expected to contain supported os / puppet version / fact combinations' do
          expect(subject).to include(
            { name: 'Distro Puppet - Archlinux rolling - Pulp 2', env: { 'BEAKER_PUPPET_COLLECTION' => 'none', 'BEAKER_SETFILE' => 'archlinuxrolling-64', 'BEAKER_FACTER_pulpcore_version' => '2' } },
            { name: 'Distro Puppet - Archlinux rolling - Pulp 3', env: { 'BEAKER_PUPPET_COLLECTION' => 'none', 'BEAKER_SETFILE' => 'archlinuxrolling-64', 'BEAKER_FACTER_pulpcore_version' => '3' } },
          )
        end
      end

      context 'with option beaker_hosts set to one node with custom roles' do
        let(:options) { super().merge(beaker_hosts: { 'foo' => 'myrole,primary.ma' }) }

        it 'is expected to contain supported os / puppet version / custom hostname / custom roles' do
          expect(subject).to include(
            { name: 'Distro Puppet - Archlinux rolling', env: { 'BEAKER_PUPPET_COLLECTION' => 'none', 'BEAKER_SETFILE' => 'archlinuxrolling-64myrole,primary.ma{hostname=foo}' } },
          )
        end
      end

      context 'with option beaker_hosts set to two node without custom roles' do
        let(:options) { super().merge(beaker_hosts: { 'foo' => nil, 'bar' => nil }) }

        it 'is expected to contain supported os / puppet version / custom hostnames / required roles for multihost' do
          expect(subject).to include(
            { name: 'Distro Puppet - Archlinux rolling', env: { 'BEAKER_PUPPET_COLLECTION' => 'none', 'BEAKER_SETFILE' => 'archlinuxrolling-64.ma{hostname=foo}-archlinuxrolling-64.a{hostname=bar}' } },
          )
        end
      end

      context 'with option beaker_hosts set to two node with custom roles' do
        let(:options) { super().merge(beaker_hosts: { 'foo' => 'primary.ma', 'bar' => 'secondary.a' }) }

        it 'is expected to contain supported os / puppet version / custom hostnames / custom roles' do
          expect(subject).to include(
            { name: 'Distro Puppet - Archlinux rolling', env: { 'BEAKER_PUPPET_COLLECTION' => 'none', 'BEAKER_SETFILE' => 'archlinuxrolling-64primary.ma{hostname=foo}-archlinuxrolling-64secondary.a{hostname=bar}' } },
          )
        end
      end

      context 'when domain is set' do
        let(:options) { super().merge(domain: 'example.com') }

        it 'is expected to contain supported os / puppet version combinations with hostname option' do
          expect(subject).to include(
            { name: 'Distro Puppet - Archlinux rolling', env: { 'BEAKER_PUPPET_COLLECTION' => 'none', 'BEAKER_SETFILE' => 'archlinuxrolling-64{hostname=archlinuxrolling-64.example.com}' } },
          )
        end
      end

      context 'when collection is set' do
        context 'with value staging' do
          let(:options) { super().merge(collection: 'staging') }

          it 'is expected to contain supported os / puppet version combinations with hostname option' do
            expect(subject).to include(
              { name: 'OpenVox 9 - CentOS 10', env: { 'BEAKER_PUPPET_COLLECTION' => 'staging', 'BEAKER_SETFILE' => 'centos10-64{hostname=centos10-64-staging}' } },
            )
            expect(subject).not_to include(
              { name: 'Distro Puppet - Archlinux rolling', env: { 'BEAKER_PUPPET_COLLECTION' => 'none', 'BEAKER_SETFILE' => 'archlinuxrolling-64' } },
            )
          end
        end

        context 'with value openvox8' do
          let(:options) { super().merge(collection: 'openvox8') }

          it 'is expected to contain supported os / puppet version combinations' do
            expect(subject).to include(
              { name: 'OpenVox 8 - CentOS 10', env: { 'BEAKER_PUPPET_COLLECTION' => 'openvox8', 'BEAKER_SETFILE' => 'centos10-64{hostname=centos10-64-openvox8}' } },
            )
            expect(subject).not_to include(
              { name: 'Distro Puppet - Archlinux rolling', env: { 'BEAKER_PUPPET_COLLECTION' => 'none', 'BEAKER_SETFILE' => 'archlinuxrolling-64' } },
            )
          end
        end
      end
    end
  end
  # rubocop:enable Layout/LineLength,RSpec/ExampleLength
end
