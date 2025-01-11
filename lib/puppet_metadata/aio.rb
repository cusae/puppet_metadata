module PuppetMetadata
  class AIO
    COMPATIBLE = {
      'AlmaLinux' => 'RedHat',
      'CentOS' => 'RedHat',
      'OracleLinux' => 'RedHat',
      'Rocky' => 'RedHat',
      'Scientific' => 'RedHat',
    }.freeze

    PUPPET_BUILDS = {
      # RPM-based
      'RedHat' => {
        '8' => [8],
        '9' => [8],
      },
      'SLES' => {
        '15' => [8],
      },
      # deb-based
      'Debian' => {
        '12' => [8],
      },
      'Ubuntu' => {
        '22.04' => [8],
        '24.04' => [8],
      },
    }.freeze

    OPENVOX_BUILDS = PUPPET_BUILDS.merge({
                                           # RPM-based
                                           'Amazon' => {
                                             '2023' => [8],
                                           },
                                           'Fedora' => {
                                             '44' => 8..9,
                                           },
                                           'RedHat' => {
                                             '8' => 8..9,
                                             '9' => 8..9,
                                             '10' => 8..9,
                                           },
                                           'Debian' => {
                                             '12' => 8..9,
                                             '13' => 8..9,
                                           },
                                           'Ubuntu' => {
                                             '22.04' => 8..9,
                                             '24.04' => 8..9,
                                             '26.04' => 8..9,
                                           },
                                         }).freeze

    PUPPET_RUBY_VERSIONS = {
      8 => '3.2',
      9 => '4.0',
    }.freeze

    OPENVOX_RUBY_VERSIONS = PUPPET_RUBY_VERSIONS

    class << self
      def find_base_os(os)
        COMPATIBLE.fetch(os, os)
      end

      def has_aio_build?(os, release, puppet_version, requirement)
        builds = (requirement == 'openvox') ? OPENVOX_BUILDS : PUPPET_BUILDS
        builds.dig(find_base_os(os), release)&.include?(puppet_version)
      end
    end
  end
end
