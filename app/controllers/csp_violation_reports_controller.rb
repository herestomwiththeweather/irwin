class CspViolationReportsController < ApplicationController
  skip_forgery_protection

  def create
    report = CspViolationReport.from_report(JSON.parse(request.body.read(5.kilobytes)))

    if report&.save
      head :no_content
    else
      head :bad_request
    end
  rescue JSON::ParserError
    head :bad_request
  end
end
