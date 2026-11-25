local checklist = {
  "Train ticket",
  "Water bottle",
  "Notebook",
}

local function show_checklist()
  for index, item in ipairs(checklist) do
    print(("%d. %s"):format(index, item))
  end
end

show_checklist()
