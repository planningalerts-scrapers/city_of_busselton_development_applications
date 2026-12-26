# frozen_string_literal: true

require_relative "../scraper"

RSpec.describe PdfPage do
  # Cut down from pdftohtml's output for the Applications Lodged PDF, with made-up applications.
  # The first address is followed by blank bold text, which must not be read as a table heading.
  def page_with_blank(blank)
    Nokogiri::XML(<<~XML).at("page")
      <page number="1">
        <text top="198" left="62" width="98"><b>Application </b></text>
        <text top="220" left="62" width="70"><b>Number </b></text>
        <text top="209" left="179" width="100"><b>Description </b></text>
        <text top="209" left="626" width="213"><b>Primary Property Address </b></text>
        <text top="243" left="62" width="83">DA00/0001 </text>
        <text top="243" left="181" width="241">Single House </text>
        <text top="243" left="627" width="127">1 Example Street, </text>
        <text top="243" left="754" width="3"><b>#{blank}</b></text>
        <text top="263" left="627" width="207">SAMPLETOWN WA  6000 </text>
        <text top="284" left="62" width="83">DA00/0002 </text>
        <text top="284" left="181" width="193">Outbuilding </text>
        <text top="284" left="627" width="163">2 Example Street, SAMPLETOWN WA  6000 </text>
      </page>
    XML
  end

  { "ordinary" => " ", "non-breaking" => "\u00A0" }.each do |kind, blank|
    it "keeps the table headings and both applications when blank bold text is #{kind} spaces" do
      page = described_class.new(page_with_blank(blank), nil)

      references = page.table_data.filter_map { |row| row.dig("Application Number", :text) }

      expect(references).to eq(%w[DA00/0001 DA00/0002])
      expect(page.table_headings.map { |heading| heading[:text] })
        .to eq(["Application Number", "Description", "Primary Property Address"])
    end
  end
end
