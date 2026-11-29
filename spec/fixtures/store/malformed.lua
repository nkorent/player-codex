-- Version 1 with one fault per note (DATA-011) and entries that are not notes.
return {
  version = 1,
  client = "forever",
  notes = {
    ["weird status"] = { name = "Weird Status", status = "weird", comment = "kept", created = 10, updated = 20, source = "codex" },
    ["no status"] = { name = "No Status", comment = "kept", created = 10, updated = 20, source = "codex" },
    ["capital status"] = { name = "Capital Status", status = "Positive", comment = "", created = 10, updated = 20, source = "codex" },
    ["number comment"] = { name = "Number Comment", status = "positive", comment = 42, created = 10, updated = 20, source = "codex" },
    ["no name"] = { status = "negative", comment = "x", created = 10, updated = 20, source = "codex" },
    ["blank name"] = { name = "", status = "negative", comment = "x", created = 10, updated = 20, source = "codex" },
    ["bad source"] = { name = "Bad Source", status = "neutral", comment = "", created = 10, updated = 20, source = "elvui" },
    ["no stamps"] = { name = "No Stamps", status = "positive", comment = "", source = "codex" },
    ["nan stamps"] = { name = "Nan Stamps", status = "positive", comment = "", created = 0 / 0, updated = 1 / 0, source = "codex" },
    ["odd details"] = { name = "Odd Details", status = "neutral", comment = "", class = 42, level = "sixty", guild = {},
      created = 10, updated = 20, source = "codex" },
    ["long comment"] = { name = "Long Comment", status = "neutral", comment = ("x"):rep(1500), created = 10, updated = 20, source = "codex" },
    ["a string"] = "Griefed us in Arathi.",
    ["a number"] = 7,
    [12] = { name = "Twelve", status = "weird" },
  },
  settings = { chatIcons = true, tooltipNotes = true, windows = {} },
}
