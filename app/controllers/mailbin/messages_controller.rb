module Mailbin
  class MessagesController < ApplicationController
    helper_method :attachment_url, :eml_url, :part_query

    content_security_policy(false)

    rescue_from Errno::ENOENT do
      redirect_to root_path
    end

    def index
      @emails = Mailbin.all
    end

    def show
      @email = Mailbin.find(params[:id])
      @inline_attachments, @attachments = @email.attachments.partition(&:inline?)

      if params[:part]
        part_type = Mime::Type.lookup(params[:part])

        if part = find_part(part_type)
          response.content_type = part_type
          render plain: part.decoded
        else
          raise AbstractController::ActionNotFound, "Email part '#{part_type}' not found in #{params[:id]}"
        end
      else
        @part = find_part(request.format, Mime[:html], Mime[:text])
      end
    end

    def destroy
      Mailbin.destroy(params[:id])
      redirect_to root_path
    end

    private

    def find_part(*formats)
      formats.each do |format|
        if part = @email.find_first_mime_type(format)
          return part
        end
      end

      if formats.any? { |f| @email.mime_type == f }
        @email
      end
    end

    def attachment_url(attachment)
      "data:application/octet-stream;charset=utf-8;base64,#{Base64.encode64(attachment.body.to_s)}"
    end

    def eml_url(email)
      "data:message/rfc822;charset=utf-8;base64,#{Base64.encode64(email.to_s)}"
    end

    def part_query(mime_type)
      request.query_parameters.merge(part: mime_type).to_query
    end
  end
end
