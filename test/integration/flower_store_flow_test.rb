require "test_helper"

class FlowerStoreFlowTest < ActionDispatch::IntegrationTest
  setup do
    @admin = AdminUser.create!(
      email: "owner@flower.test",
      username: "owner_admin",
      name: "Owner",
      password: "SecretPass!123",
      password_confirmation: "SecretPass!123"
    )
    @store = StoreSetting.current
    @package = Package.create!(name: "Test Bouquet", price: 50.00, active: true)
    @portfolio = PortfolioItem.create!(title: "Test Rose", category: "Bouquets", price: 65.00)
  end

  test "public storefront renders store info, map, packages, and portfolio" do
    get root_path
    assert_response :success
    assert_includes response.body, @store.store_name
    assert_includes response.body, @package.name
    assert_includes response.body, @portfolio.title
    assert_includes response.body, "maps.google.com/maps"
  end

  test "guest can place pay_later order without account" do
    assert_difference "Order.count", 1 do
      post orders_path, params: {
        order: {
          selected_item: "Package:#{@package.id}",
          customer_name: "Abebe Bikila",
          customer_phone: "+251911000000",
          fulfillment_type: "pickup",
          payment_method: "pay_later"
        }
      }
    end

    order = Order.last
    assert_redirected_to order_path(order.order_number)
    assert_equal "unpaid", order.payment_status
    assert_equal 1, order.quantity
    assert_equal 50.00, order.total_price.to_f
  end

  test "pay_now order requires receipt_image and succeeds when attached" do
    assert_no_difference "Order.count" do
      post orders_path, params: {
        order: {
          selected_item: "PortfolioItem:#{@portfolio.id}",
          customer_name: "Sara",
          customer_phone: "+251911223344",
          fulfillment_type: "delivery",
          delivery_address: "Bole Road",
          quantity: 1,
          payment_method: "pay_now"
        }
      }
    end
    assert_response :unprocessable_entity

    receipt = Rack::Test::UploadedFile.new(
      StringIO.new("<svg xmlns='http://www.w3.org/2000/svg' width='10' height='10'></svg>"),
      "image/svg+xml",
      original_filename: "receipt.svg"
    )

    assert_difference "Order.count", 1 do
      post orders_path, params: {
        order: {
          selected_item: "PortfolioItem:#{@portfolio.id}",
          customer_name: "Sara",
          customer_phone: "+251911223344",
          fulfillment_type: "delivery",
          delivery_address: "Bole Road",
          quantity: 1,
          payment_method: "pay_now",
          receipt_image: receipt
        }
      }
    end

    order = Order.last
    assert_equal "pending_verification", order.payment_status
    assert order.receipt_image.attached?
  end

  test "admin can sign in, update store settings, and verify payment" do
    get admin_root_path
    assert_redirected_to admin_login_path

    post admin_login_path, params: { login: @admin.email, password: "SecretPass!123" }
    assert_redirected_to admin_root_path

    patch admin_store_setting_path, params: {
      store_setting: {
        store_name: "Lily & Co",
        latitude: 9.03,
        longitude: 38.74
      }
    }
    assert_redirected_to edit_admin_store_setting_path
    assert_equal "Lily & Co", StoreSetting.current.store_name

    order = Order.create!(
      orderable: @package,
      customer_name: "Mimi",
      customer_phone: "555-1234",
      fulfillment_type: "pickup",
      quantity: 1,
      payment_method: "pay_now",
      receipt_image: { io: StringIO.new("<svg/>"), filename: "r.svg", content_type: "image/svg+xml" }
    )

    patch verify_payment_admin_order_path(order)
    order.reload
    assert_equal "verified", order.payment_status
    assert_equal "confirmed", order.order_status
  end

  test "visitor can switch language between English and Amharic" do
    get switch_locale_path(:am)
    assert_response :redirect

    get root_path
    assert_response :success
    assert_includes response.body, "የአበባ ፓኬጆች"
    assert_includes response.body, "አሁን ይዘዙ"

    get switch_locale_path(:en)
    get root_path
    assert_includes response.body, "Floral Packages"
  end

  test "admin can customize storefront background and color theme" do
    post admin_login_path, params: { login: @admin.username, password: "SecretPass!123" }

    patch admin_store_setting_path, params: {
      store_setting: {
        bg_color: "#F0F4F8",
        surface_color: "#FFFFFF",
        primary_color: "#2B3A67",
        accent_color: "#E84855",
        ink_color: "#1B1F3B"
      }
    }
    assert_redirected_to edit_admin_store_setting_path

    get root_path
    assert_response :success
    assert_includes response.body, "--bg: #F0F4F8;"
    assert_includes response.body, "--primary: #2B3A67;"
    assert_includes response.body, "--accent: #E84855;"
  end

  test "admin login supports username or email and enforces secure passwords" do
    too_short = AdminUser.new(
      email: "short@flower.test",
      username: "shortuser",
      name: "Short",
      password: "Abc123!",
      password_confirmation: "Abc123!"
    )
    assert_not too_short.valid?
    assert too_short.errors[:password].any?

    mismatch = AdminUser.new(
      email: "mismatch@flower.test",
      username: "mismatchuser",
      name: "Mismatch",
      password: "Abcd123!",
      password_confirmation: "Abcd123?"
    )
    assert_not mismatch.valid?
    assert mismatch.errors[:password_confirmation].any?

    valid_min8 = AdminUser.new(
      email: "min8@flower.test",
      username: "min8user",
      name: "Min8",
      password: "Abcd123!",
      password_confirmation: "Abcd123!"
    )
    assert valid_min8.valid?

    post admin_login_path, params: { login: "OWNER_ADMIN", password: "SecretPass!123" }
    assert_redirected_to admin_root_path

    delete admin_logout_path
    assert_redirected_to admin_login_path

    post admin_login_path, params: { login: @admin.email, password: "wrong" }
    assert_response :unprocessable_entity
  end

  test "admin can upload and remove shop photos displayed beside the map" do
    post admin_login_path, params: { login: @admin.username, password: "SecretPass!123" }

    photo1 = Rack::Test::UploadedFile.new(
      StringIO.new("<svg xmlns='http://www.w3.org/2000/svg' width='20' height='20'></svg>"),
      "image/svg+xml",
      original_filename: "shop1.svg"
    )
    photo2 = Rack::Test::UploadedFile.new(
      StringIO.new("<svg xmlns='http://www.w3.org/2000/svg' width='20' height='20'></svg>"),
      "image/svg+xml",
      original_filename: "shop2.svg"
    )

    patch admin_store_setting_path, params: {
      store_setting: {
        store_name: "Atelier Flora",
        shop_photos: [ photo1, photo2 ]
      }
    }
    assert_redirected_to edit_admin_store_setting_path
    assert_equal 2, StoreSetting.current.shop_photos.count

    get root_path
    assert_response :success
    assert_includes response.body, "Inside Our Shop"
    assert_includes response.body, "shop-photo-thumb"

    first_photo = StoreSetting.current.shop_photos.first
    delete remove_shop_photo_admin_store_setting_path(attachment_id: first_photo.id)
    assert_redirected_to edit_admin_store_setting_path
    assert_equal 1, StoreSetting.current.shop_photos.count
  end

  test "admin can create new admins and store clerks with view-only order access" do
    post admin_login_path, params: { login: @admin.username, password: "SecretPass!123" }

    assert_difference "AdminUser.count", 1 do
      post admin_admin_users_path, params: {
        admin_user: {
          name: "Clerk Hana",
          username: "clerk_hana",
          email: "hana@flower.test",
          role: "clerk",
          password: "ClerkPass!123",
          password_confirmation: "ClerkPass!123"
        }
      }
    end
    assert_redirected_to admin_admin_users_path

    clerk = AdminUser.find_by!(username: "clerk_hana")
    assert clerk.clerk?

    order = Order.create!(
      orderable: @package,
      customer_name: "Dawit",
      customer_phone: "555-8888",
      fulfillment_type: "pickup",
      quantity: 1,
      payment_method: "pay_later"
    )

    delete admin_logout_path
    post admin_login_path, params: { login: "clerk_hana", password: "ClerkPass!123" }
    assert_redirected_to admin_root_path

    # Clerk sees dedicated Clerk Dashboard
    get admin_root_path
    assert_response :success
    assert_includes response.body, "Clerk Dashboard"
    assert_includes response.body, order.order_number

    # Clerk can view orders index and show
    get admin_orders_path
    assert_response :success
    assert_includes response.body, order.order_number

    get admin_order_path(order)
    assert_response :success

    # Clerk can attach a payment screenshot for pickup orders
    receipt = Rack::Test::UploadedFile.new(
      StringIO.new("<svg xmlns='http://www.w3.org/2000/svg' width='10' height='10'></svg>"),
      "image/svg+xml",
      original_filename: "pickup_receipt.svg"
    )
    patch attach_receipt_admin_order_path(order), params: { order: { receipt_image: receipt } }
    assert_redirected_to admin_order_path(order)
    order.reload
    assert order.receipt_image.attached?
    assert_equal "pending_verification", order.payment_status

    # Clerk cannot attach receipt via this endpoint for delivery orders
    delivery_order = Order.create!(
      orderable: @package,
      customer_name: "Lensa",
      customer_phone: "555-9999",
      fulfillment_type: "delivery",
      delivery_address: "Kazanchis",
      quantity: 1,
      payment_method: "pay_later"
    )
    patch attach_receipt_admin_order_path(delivery_order), params: { order: { receipt_image: receipt } }
    assert_redirected_to admin_order_path(delivery_order)
    assert_not delivery_order.reload.receipt_image.attached?

    # Clerk cannot verify payments, change status, or access admin-only sections
    patch verify_payment_admin_order_path(order)
    assert_redirected_to admin_root_path
    assert_equal "pending_verification", order.reload.payment_status

    patch admin_order_path(order), params: { order: { order_status: "completed" } }
    assert_redirected_to admin_root_path
    assert_equal "pending", order.reload.order_status

    get admin_packages_path
    assert_redirected_to admin_root_path

    get edit_admin_store_setting_path
    assert_redirected_to admin_root_path

    get admin_admin_users_path
    assert_redirected_to admin_root_path
  end
end
