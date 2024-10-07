defmodule TimeManagerWeb.ClocksHTML do
  use TimeManagerWeb, :html

  embed_templates "clocks_html/*"

  @doc """
  Renders a clocks form.
  """
  attr :changeset, Ecto.Changeset, required: true
  attr :action, :string, required: true

  def clocks_form(assigns)
end
