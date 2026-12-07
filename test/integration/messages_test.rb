require "test_helper"

class MessagesTest < ActionDispatch::IntegrationTest
  setup do
    @original_settings = ActionMailer::Base.mailbin_settings
    ActionMailer::Base.mailbin_settings = { location: Dir.mktmpdir }

    @mail = UserMailer.welcome.message
    Mailbin::DeliveryMethod.new(Mailbin.settings).deliver!(@mail)
  end

  teardown do
    FileUtils.rm_rf Mailbin.settings[:location]
    ActionMailer::Base.mailbin_settings = @original_settings
  end

  test "index lists messages" do
    get "/mailbin"
    assert_response :success
    assert_select "a[href=?]", "/mailbin/messages/#{@mail.message_id}", text: "Welcome"
  end

  test "show renders headers, attachments and the format switcher" do
    get "/mailbin/messages/#{@mail.message_id}"
    assert_response :success
    assert_select "#subject", "Welcome"
    assert_select "#to", "to@example.org"
    assert_select "a[download=?]", "file.zip"
    assert_select "a[download=?]", "logo.png"
    assert_select "select#part option", 2
    assert_select "iframe[src=?]", "?part=text%2Fhtml"
  end

  test "show renders the html part with inline images" do
    get "/mailbin/messages/#{@mail.message_id}?part=text%2Fhtml"
    assert_response :success
    assert_equal "text/html", response.media_type
    assert_includes response.body, "User#welcome"
    assert_includes response.body, 'src="data:image/png;base64,'
  end

  test "show renders the text part" do
    get "/mailbin/messages/#{@mail.message_id}?part=text%2Fplain"
    assert_response :success
    assert_equal "text/plain", response.media_type
    assert_includes response.body, "Hi, find me in app/views/user_mailer/welcome.text.erb"
  end

  test "show renders a single-part message" do
    mail = Mail.new(from: "from@example.org", to: "to@example.org", subject: "Plain", body: "Just text")
    Mailbin::DeliveryMethod.new(Mailbin.settings).deliver!(mail)

    get "/mailbin/messages/#{mail.message_id}"
    assert_select "iframe[src=?]", "?part=text%2Fplain"

    get "/mailbin/messages/#{mail.message_id}?part=text%2Fplain"
    assert_equal "Just text", response.body
  end

  test "show returns not found when the part does not exist" do
    get "/mailbin/messages/#{@mail.message_id}?part=application%2Fjson"
    assert_response :not_found
  end

  test "destroy deletes the message" do
    delete "/mailbin/messages/#{@mail.message_id}"
    assert_redirected_to "/mailbin/"
    assert_empty Mailbin.all
  end

  test "clear deletes all messages" do
    delete "/mailbin/messages/clear"
    assert_redirected_to "/mailbin/"
    assert_empty Mailbin.all
  end
end
