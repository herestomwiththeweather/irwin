class CreateCspViolationReports < ActiveRecord::Migration[8.1]
  def change
    create_table :csp_violation_reports do |t|
      t.string :violated_directive
      t.string :effective_directive
      t.text :blocked_uri
      t.text :document_uri
      t.text :source_file
      t.integer :line_number
      t.integer :column_number
      t.string :disposition
      t.text :original_policy
      t.timestamps
    end
  end
end
