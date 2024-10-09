alias WorkingTime.Workingtime

# Read quotes from the JSON file
time_path = "priv/repo/time_clock.json"
time_path
|> File.read!()
|> Jason.decode!()
|> Enum.each(fn attrs ->
	# Construct a quote struct and attempt to insert it
	wortkingtime = %{time: attrs["time"], status: attrs["status"], user_id: attrs["user_id"]}
	case TimeManager.WorkingTime.create_workingtime(wortkingtime) do
		{:ok, _workingtime} -> :ok
		{:error, _changeset} -> :duplicate
	end
end)
