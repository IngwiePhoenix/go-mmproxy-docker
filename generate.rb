mappings = ARGV[0].split(",")

programs = mappings.map do |mapping|
  protocol, listen, target = mapping.split(":")

  raise "Invalid mapping: #{mapping}" unless
    protocol && listen && target

  raise "Invalid protocol: #{protocol}" unless
    %w[tcp udp].include?(protocol)

  [listen, target].each do |port|
    number = port.to_i

    raise "Invalid port: #{port}" unless
      number.between?(1, 65535) && number.to_s == port
  end

  {
    name: "mmproxy_#{protocol}_#{listen}",
    protocol: protocol,
    listen: listen,
    target: target
  }
end

raise "No mappings configured" if programs.empty?

config = File.read("/etc/supervisord.conf")

programs.each do |program|
  config << <<~INI

    [program:#{program[:name]}]
    command=/usr/local/bin/go-mmproxy -l 0.0.0.0:#{program[:listen]} -4 127.0.0.1:#{program[:target]} -6 [::1]:#{program[:target]} -p #{program[:protocol]}
  INI
end

File.open("/run/supervisord.conf", "w") do |file|
  file.write(config)
end
