require "test_helper"

class ReservationsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @reservation = reservations(:masuo)
  end

  test "should get index" do
    get reservations_url
    assert_response :success
  end

  test "should get new" do
    get new_reservation_url
    assert_response :success
  end

  test "create shows the confirmation page and does not save yet" do
    assert_no_difference("Reservation.count") do
      post reservations_url, params: {
        reservation: {
          check_in: "2030-01-01",
          check_out: "2030-01-03",
          guest_name: "Katsuo",
          guest_phone: "01-0000-0000",
          requested_room_id: rooms(:single_1).id
        }
      }
    end

    assert_response :unprocessable_content
    assert_select "h1", "Confirm reservation"
  end

  test "should show reservation" do
    get reservation_url(@reservation)
    assert_response :success
  end

  test "should get edit" do
    get edit_reservation_url(@reservation)
    assert_response :success
  end

  test "update shows the confirmation page and does not save yet" do
    patch reservation_url(@reservation), params: {
      reservation: {
        check_in: @reservation.check_in,
        check_out: @reservation.check_out,
        guest_name: "Updated Name",
        guest_phone: @reservation.guest_phone,
        requested_room_id: @reservation.requested_room_id
      }
    }

    assert_response :unprocessable_content
    assert_select "h1", "Confirm reservation"
    assert_equal "Masuo Fuguta", @reservation.reload.guest_name
  end

  test "should destroy reservation" do
    assert_difference("Reservation.count", -1) do
      delete reservation_url(@reservation)
    end

    assert_redirected_to reservations_url
  end
end
