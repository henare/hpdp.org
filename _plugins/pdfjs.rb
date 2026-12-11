# Serves pdf.js from the pdfjs-dist npm package (run `npm ci` before building)
# at /assets/pdfjs/. Uses the legacy build, which supports older browsers.
module PdfJs
  SOURCE_DIR = File.join("node_modules", "pdfjs-dist", "legacy", "build")
  FILES = %w[pdf.min.mjs pdf.worker.min.mjs].freeze

  class File < Jekyll::StaticFile
    def destination(dest)
      ::File.join(dest, "assets", "pdfjs", name)
    end

    def url
      "/assets/pdfjs/#{name}"
    end
  end

  class Generator < Jekyll::Generator
    safe true

    def generate(site)
      FILES.each do |name|
        unless ::File.exist?(::File.join(site.source, SOURCE_DIR, name))
          raise "pdf.js is missing from #{SOURCE_DIR}. Run `npm ci` before building."
        end

        site.static_files << PdfJs::File.new(site, site.source, SOURCE_DIR, name)
      end
    end
  end
end
