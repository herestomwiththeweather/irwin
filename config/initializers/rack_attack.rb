class Rack::Attack
  Rack::Attack.blocklist('deny from blocklist') do |req|
    IpBlock.blocked?(req.env['action_dispatch.remote_ip'].to_s)
  end

  Rack::Attack.throttle('csp reports by ip', limit: 50, period: 30.seconds) do |req|
    if req.post? && req.path == '/csp-violation-report-endpoint'
      req.env['action_dispatch.remote_ip'].to_s
    end
  end
end
