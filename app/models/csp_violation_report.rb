class CspViolationReport < ApplicationRecord
  # Maps keys of a report-uri ("application/csp-report") body to columns.
  REPORT_KEYS = {
    'violated-directive' => :violated_directive,
    'effective-directive' => :effective_directive,
    'blocked-uri' => :blocked_uri,
    'document-uri' => :document_uri,
    'source-file' => :source_file,
    'line-number' => :line_number,
    'column-number' => :column_number,
    'disposition' => :disposition,
    'original-policy' => :original_policy
  }.freeze

  validates :violated_directive, presence: true

  # Builds an unsaved report from a parsed request body such as
  # {"csp-report" => {"violated-directive" => "...", ...}}.
  # Returns nil if the body is not in that shape.
  def self.from_report(body)
    report = body['csp-report'] if body.is_a?(Hash)
    return unless report.is_a?(Hash)

    new(report.slice(*REPORT_KEYS.keys).transform_keys(REPORT_KEYS))
  end
end
