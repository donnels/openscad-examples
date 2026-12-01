#!/usr/bin/env ruby
require 'base64'
require 'digest'
require 'fileutils'
require 'json'
require 'kramdown'
require 'kramdown-asciidoc'
require 'kramdown-parser-gfm'

def text(value)
  value.is_a?(Array) ? value.join : value.to_s
end

def listing(value, language: nil)
  content = text(value).gsub(/\e\[[0-?]*[ -\/]*[@-~]/, '').rstrip
  return '' if content.empty?

  fence = '-' * [4, content.lines.map { |line| line.strip.match?(/\A-+\z/) ? line.strip.length + 1 : 0 }.max].max
  "#{language ? "[source,#{language}]" : '[listing]'}\n#{fence}\n#{content}\n#{fence}\n\n"
end

Dir.chdir(__dir__) do
  assets = []
  FileUtils.mkdir_p('generated-assets')
  document = <<~ADOC
    ifndef::book-flag[]
    = Jupyter notebooks
    :localdir: ./
    endif::book-flag[]

    ifdef::book-flag[]
    :notebooks-parent-localdir: {localdir}
    :notebooks-parent-imagesdir: {imagesdir}
    :localdir: ./jupyter/
    endif::book-flag[]
    :imagesdir: {localdir}

  ADOC

  Dir.glob('**/*.ipynb').sort.each do |path|
    notebook = JSON.parse(File.read(path))
    raise "Unsupported notebook format in #{path}" unless notebook.fetch('nbformat') == 4

    language = notebook.fetch('metadata').dig('language_info', 'name').to_s.downcase
    language = language == 'openscad' ? 'openscad' : 'text'
    id = Digest::SHA256.hexdigest(path)[0, 16]
    document << "[[notebook-#{id}]]\n== #{File.basename(path, '.ipynb')}\n\n"
    document << "ifdef::book-flag[]\n"
    document << "link:++https://github.com/donnels/openscad-examples/blob/main/jupyter/#{path.gsub(' ', '%20')}++[Open notebook]\n"
    document << "endif::book-flag[]\nifndef::book-flag[]\n"
    document << "link:++./#{path}++[Open notebook]\nendif::book-flag[]\n\n"

    notebook.fetch('cells').each_with_index do |cell, cell_index|
      case cell.fetch('cell_type')
      when 'markdown'
        markdown = Kramdown::Document.new(text(cell.fetch('source')), input: 'GFM').to_asciidoc
        document << markdown.gsub(/^(=+) /) { "#{'=' * (Regexp.last_match(1).length + 2)} " } << "\n\n"
      when 'code'
        document << listing(cell.fetch('source'), language: language)
        cell.fetch('outputs').each_with_index do |output, output_index|
          case output.fetch('output_type')
          when 'stream'
            document << listing(output.fetch('text'))
          when 'error'
            document << listing(output.fetch('traceback'))
          when 'display_data', 'execute_result'
            data = output.fetch('data')
            mime = %w[image/png image/jpeg image/svg+xml].find { |type| data.key?(type) }
            if mime
              extension = { 'image/png' => 'png', 'image/jpeg' => 'jpg', 'image/svg+xml' => 'svg' }.fetch(mime)
              asset = "generated-assets/#{id}-#{cell_index}-#{output_index}.#{extension}"
              content = text(data.fetch(mime))
              content = Base64.strict_decode64(content.delete("\r\n")) unless extension == 'svg'
              File.binwrite(asset, content)
              assets << asset
              document << "image::#{asset}[Saved notebook output]\n\n"
            elsif data.key?('text/plain')
              document << listing(data.fetch('text/plain'))
            else
              raise "Unsupported saved output #{data.keys.join(', ')} in #{path}, cell #{cell_index}"
            end
          else
            raise "Unsupported output type #{output['output_type']} in #{path}, cell #{cell_index}"
          end
        end
      when 'raw'
        document << listing(cell.fetch('source'))
      else
        raise "Unsupported cell type #{cell['cell_type']} in #{path}, cell #{cell_index}"
      end
    end
  end

  document << <<~ADOC
    ifdef::book-flag[]
    :localdir: {notebooks-parent-localdir}
    :imagesdir: {notebooks-parent-imagesdir}
    :!notebooks-parent-localdir:
    :!notebooks-parent-imagesdir:
    endif::book-flag[]
  ADOC
  File.write('index.adoc', document)
  Dir.glob('generated-assets/*').each do |asset|
    File.delete(asset) if File.basename(asset).match?(/\A[0-9a-f]{16}-\d+-\d+\.(png|jpg|svg)\z/) && !assets.include?(asset)
  end
end
