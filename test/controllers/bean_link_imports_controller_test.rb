require "test_helper"

class BeanLinkImportsControllerTest < ActionDispatch::IntegrationTest
  test "a roaster creates a public link and a signed-in member reviews it before saving a private bag" do
    get new_bean_import_link_path
    assert_response :success
    assert_select 'form[data-turbo="false"][action=?]', bean_import_link_path

    assert_no_difference "Bean.count" do
      post bean_import_link_path, params: { coffee: {
        name: "Apas & Friends", roaster_name: "Kaffeemacher:innen", bag_size_grams: "250,5",
        process: "Natural", purchase_price: "10", notes: "private", workspace_id: workspaces(:other_household).id
      } }
    end
    assert_response :success
    link = css_select("input#generated_bean_import_link").first["value"]

    get link
    assert_redirected_to new_session_path

    user = users(:two)
    user.update!(active_workspace: workspaces(:household))
    post session_path, params: { email_address: user.email_address, password: "password" }
    assert_redirected_to link

    assert_no_difference "Bean.count" do
      follow_redirect!
    end
    assert_response :success
    assert_select "input#bean_name[value=?]", "Apas & Friends"
    assert_select "input#bean_bag_size_grams[value=?]", "250.5"
    assert_select "input#bean_process[value=Natural]"
    assert_select "input#bean_purchase_price:not([value])"
    assert_select "textarea#bean_notes", text: ""

    assert_no_difference -> { workspaces(:other_household).beans.count } do
      assert_difference -> { workspaces(:household).beans.count }, 1 do
        post beans_path, params: { bean: { name: "Apas & Friends", bag_size_grams: "250.5", process: "Natural" } }
      end
    end
    bean = workspaces(:household).beans.order(:created_at).last
    assert bean.stock?
    assert_equal 250.5, bean.remaining_grams
    assert_nil bean.public_bean_share
  end

  test "a copied native link can be opened on another instance without contacting its host" do
    template = BeanImportTemplate.encode("name" => "Portable Coffee")
    sign_in_as(users(:one))

    get new_bean_link_import_path
    assert_select 'form[data-turbo="false"][action=?]', bean_link_import_path

    post bean_link_import_path, params: {
      bean_link: "https://another-instance.example/bean-import?bean_template=#{template}"
    }

    assert_response :success
    assert_select "input#bean_name[value=?]", "Portable Coffee"
  end

  test "a Beanconqueror link prefills the normal bean form without writing a bean or importing a price" do
    sign_in_as(users(:one))
    payload = {
      "name" => "Apas", "roaster" => "Kaffeemacher:innen", "weight" => 250, "cost" => 7.90,
      "bean_roasting_type" => 1, "url" => "www.kaffeemacher.de", "error" => nil,
      "bean_information" => [ { "country" => "Brasilien", "processing" => " Natural" } ]
    }
    fetched_codes = []
    with_stubbed_singleton_method(BeanconquerorBeanLink, :fetch, ->(code) { fetched_codes << code; payload }) do
      assert_no_difference "Bean.count" do
        post bean_link_import_path, params: { bean_link: "https://beanconqueror.com/?qr=b752c21b" }
      end
    end

    assert_equal [ "b752c21b" ], fetched_codes
    assert_response :success
    assert_select "input#bean_name[value=Apas]"
    assert_select "input#bean_roaster_name[value=?]", "Kaffeemacher:innen"
    assert_select "input#bean_country[value=Brasilien]"
    assert_select "input#bean_process[value=Natural]"
    assert_select "input#bean_purchase_url[value=?]", "https://www.kaffeemacher.de"
    assert_select "input#bean_purchase_price:not([value])"
  end

  test "a viewer cannot preview either kind of import" do
    memberships(:member).update!(role: "viewer")
    user = users(:two)
    user.update!(active_workspace: workspaces(:household))
    sign_in_as(user)

    template = BeanImportTemplate.encode("name" => "Private Coffee")
    get bean_link_import_path(bean_template: template)
    assert_redirected_to root_path

    post bean_link_import_path, params: { bean_link: "https://beanconqueror.com/?qr=b752c21b" }
    assert_redirected_to root_path
  end

  test "invalid links and unavailable Beanconqueror beans can be corrected without saving anything" do
    sign_in_as(users(:one))

    post bean_link_import_path, params: { bean_link: "https://beanconqueror.com.example/?qr=b752c21b" }
    assert_response :unprocessable_entity
    assert_select "[role=alert]", I18n.t("bean_link_imports.errors.invalid")

    with_stubbed_singleton_method(BeanconquerorBeanLink, :fetch, ->(_code) { { "error" => { "errorCode" => "beannotapproved" } } }) do
      post bean_link_import_path, params: { bean_link: "https://beanconqueror.com/?qr=b752c21b" }
    end
    assert_response :unprocessable_entity
    assert_select "[role=alert]", I18n.t("bean_link_imports.errors.unavailable")
  end

  test "the public generator rejects unsafe catalog fields without reflecting a link" do
    post bean_import_link_path, params: { coffee: { name: "Apas", purchase_url: "javascript:alert(1)" } }
    assert_response :unprocessable_entity
    assert_select "input#generated_bean_import_link", count: 0
  end

  test "malformed or duplicate link payloads produce a normal form error" do
    sign_in_as(users(:one))
    template = Base64.urlsafe_encode64('{"v":1,"bean":[1,2]}', padding: false)

    get bean_link_import_path(bean_template: template)
    assert_response :unprocessable_entity

    post bean_link_import_path, params: { bean_link: "https://beanconqueror.com/?qr=b752c21b&qr=deadbeef" }
    assert_response :unprocessable_entity
  end
end
