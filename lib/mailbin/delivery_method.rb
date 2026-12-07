module Mailbin
  class DeliveryMethod
    attr_accessor :settings

    def initialize(options = {})
      self.settings = options
    end

    def deliver!(mail)
      mail.message_id = SecureRandom.uuid

      FileUtils.mkdir_p(settings[:location])
      File.write(location_for(mail), mail.encoded)
    end

    private

    def location_for(mail)
      File.join(settings[:location], mail.message_id + ".eml")
    end
  end
end
