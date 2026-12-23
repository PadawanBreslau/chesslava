module Frontend
  class ListWorksheetsController < StudioController
    before_action :authenticate_account!
    before_action :load_worksheet

    def show
      no_store
      respond_to do |format|
        format.json { render json: @positions.as_json(only: %i[id fen solution]) }
        format.pdf { download("pdf", render_pdf) }
        format.jpeg { download(*WorksheetImages.call(render_pdf)) }
      end
    end

    def branding
      no_store
      render json: WorksheetBranding.new(current_account).preview
    end

    private

    def load_worksheet
      @list = PositionListFinder.call(visible_lists, params[:list_id])
      @positions = @list.positions.order(:ordinal_number).select(:id, :fen, :solution)
    end

    def render_pdf
      branding = WorksheetBranding.new(current_account)
      WorksheetPdf.new(title: @list.name, positions: @positions, options: worksheet_options,
                       creator: checked?(:creator) ? branding.creator : nil,
                       footer: checked?(:footer) ? branding.footer : nil,
                       locale: StudioLocale.resolve(current_account.preferred_language)).render
    end

    def download(extension, data)
      send_data data, filename: "#{@list.slug}.#{extension}", disposition: "attachment"
    end

    def worksheet_options
      { columns: export_columns, student_header: checked?(:student_header, true),
        writing_lines: checked?(:writing_lines, true), coordinates: checked?(:coordinates),
        answer_key: checked?(:answer_key) }
    end

    def export_columns
      value = params[:columns].to_s
      value.match?(/\A[1-4]\z/) ? value.to_i : 3
    end

    def checked?(key, default = false)
      value = params[key]
      return true if value == "true"
      return false if value == "false"

      default
    end
  end
end
