module Mailbin
  class InlinePreviewInterceptor < ActionMailer::InlinePreviewInterceptor
    private
      # Stored emails are already transfer-encoded, so decode before embedding
      def data_url(part)
        "data:#{part.mime_type};base64,#{strict_encode64(part.body.decoded)}"
      end
  end
end
