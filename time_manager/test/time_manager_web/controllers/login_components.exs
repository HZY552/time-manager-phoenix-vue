defmodule UserRole do
  def set_user_role(user_id) do
    case HTTPoison.get("http://localhost:4000/api/users/#{user_id}") do
      {:ok, %HTTPoison.Response{status_code: 200, body: body}} ->
        data = Jason.decode!(body)
        role = data["data"]["role"]
        id = data["data"]["id"]

        # Simulons la définition des cookies et l'affichage d'un message
        # Dans un vrai projet, vous utiliseriez probablement un module spécifique pour gérer les cookies
        Process.put(:role, role)
        Process.put(:id, id)

        {:ok, "User roles found!"}

      {:ok, %HTTPoison.Response{status_code: 404}} ->
        {:error, "User not found"}

      {:error, %HTTPoison.Error{reason: reason}} ->
        {:error, "Error: #{reason}"}
    end
  end
end

# Test unitaire
defmodule UserRoleTest do
  use ExUnit.Case
  import Mock

  describe "set_user_role/1" do
    test "successful request" do
      user_id = 123
      mock_response = %HTTPoison.Response{
        status_code: 200,
        body: Jason.encode!(%{"data" => %{"role" => "admin", "id" => user_id}})
      }

      with_mock HTTPoison, [get: fn(_url) -> {:ok, mock_response} end] do
        assert {:ok, "User roles found!"} = UserRole.set_user_role(user_id)
        assert Process.get(:role) == "admin"
        assert Process.get(:id) == user_id
      end
    end

    test "user not found" do
      user_id = 456
      mock_response = %HTTPoison.Response{status_code: 404, body: ""}

      with_mock HTTPoison, [get: fn(_url) -> {:ok, mock_response} end] do
        assert {:error, "User not found"} = UserRole.set_user_role(user_id)
      end
    end

    test "network error" do
      user_id = 789
      mock_error = %HTTPoison.Error{reason: "network error"}

      with_mock HTTPoison, [get: fn(_url) -> {:error, mock_error} end] do
        assert {:error, "Error: network error"} = UserRole.set_user_role(user_id)
      end
    end
  end
end
