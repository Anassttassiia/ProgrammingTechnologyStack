require_relative "inventory"

path = ARGV[0] || File.join(__dir__, "data", "products.json")

begin
  total = Inventory.total(Inventory.load(path))
  puts format("%d.%02d грн", total / 100, total % 100)
rescue Inventory::ReadError => error
  warn error.message
  exit 3
rescue Inventory::DataError => error
  warn error.message
  exit 2
end
