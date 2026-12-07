require "test_helper"

class DeliveryMethodTest < ActiveSupport::TestCase
  test "keeps Bcc recipients in the stored message" do
    Dir.mktmpdir do |location|
      mail = Mail.new(bcc: "bcc@example.org")
      Mailbin::DeliveryMethod.new(location: location).deliver!(mail)

      assert_equal [ "bcc@example.org" ], Mail.read(File.join(location, "#{mail.message_id}.eml")).bcc
    end
  end
end
