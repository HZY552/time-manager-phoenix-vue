defmodule TimeManagerWeb.ClocksControllerTest do
  use TimeManagerWeb.ConnCase

  import TimeManager.ClockFixtures

  @create_attrs %{name: "some name"}
  @update_attrs %{name: "some updated name"}
  @invalid_attrs %{name: nil}

  describe "index" do
    test "lists all clocks", %{conn: conn} do
      conn = get(conn, ~p"/clocks")
      assert html_response(conn, 200) =~ "Listing Clocks"
    end
  end

  describe "new clocks" do
    test "renders form", %{conn: conn} do
      conn = get(conn, ~p"/clocks/new")
      assert html_response(conn, 200) =~ "New Clocks"
    end
  end

  describe "create clocks" do
    test "redirects to show when data is valid", %{conn: conn} do
      conn = post(conn, ~p"/clocks", clocks: @create_attrs)

      assert %{id: id} = redirected_params(conn)
      assert redirected_to(conn) == ~p"/clocks/#{id}"

      conn = get(conn, ~p"/clocks/#{id}")
      assert html_response(conn, 200) =~ "Clocks #{id}"
    end

    test "renders errors when data is invalid", %{conn: conn} do
      conn = post(conn, ~p"/clocks", clocks: @invalid_attrs)
      assert html_response(conn, 200) =~ "New Clocks"
    end
  end

  describe "edit clocks" do
    setup [:create_clocks]

    test "renders form for editing chosen clocks", %{conn: conn, clocks: clocks} do
      conn = get(conn, ~p"/clocks/#{clocks}/edit")
      assert html_response(conn, 200) =~ "Edit Clocks"
    end
  end

  describe "update clocks" do
    setup [:create_clocks]

    test "redirects when data is valid", %{conn: conn, clocks: clocks} do
      conn = put(conn, ~p"/clocks/#{clocks}", clocks: @update_attrs)
      assert redirected_to(conn) == ~p"/clocks/#{clocks}"

      conn = get(conn, ~p"/clocks/#{clocks}")
      assert html_response(conn, 200) =~ "some updated name"
    end

    test "renders errors when data is invalid", %{conn: conn, clocks: clocks} do
      conn = put(conn, ~p"/clocks/#{clocks}", clocks: @invalid_attrs)
      assert html_response(conn, 200) =~ "Edit Clocks"
    end
  end

  describe "delete clocks" do
    setup [:create_clocks]

    test "deletes chosen clocks", %{conn: conn, clocks: clocks} do
      conn = delete(conn, ~p"/clocks/#{clocks}")
      assert redirected_to(conn) == ~p"/clocks"

      assert_error_sent 404, fn ->
        get(conn, ~p"/clocks/#{clocks}")
      end
    end
  end

  defp create_clocks(_) do
    clocks = clocks_fixture()
    %{clocks: clocks}
  end
end
