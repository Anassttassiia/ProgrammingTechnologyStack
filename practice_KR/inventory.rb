require "json"

module Inventory
  class Error < StandardError; end
  class ReadError < Error; end
  class DataError < Error; end

  def self.load(path)
    products = JSON.parse(File.read(path, encoding: "UTF-8"))
    raise DataError, "Корінь JSON має бути масивом" unless products.is_a?(Array)

    products.each_with_index do |product, index|
      number = index + 1
      raise DataError, "Запис №#{number}: має бути об'єктом" unless product.is_a?(Hash)

      name = product["name"]
      if !name.is_a?(String) || name.strip.empty?
        raise DataError, "Запис №#{number}: name має бути непорожнім рядком"
      end

      ["price_in_kopecks", "quantity"].each do |field|
        value = product[field]
        if !value.is_a?(Integer) || value < 0
          raise DataError, "Запис №#{number}: #{field} має бути цілим невід'ємним числом"
        end
      end
    end

    products
  rescue Errno::ENOENT
    raise ReadError, "Файл не знайдено: #{path}"
  rescue JSON::ParserError
    raise DataError, "Файл містить неправильний JSON"
  end

  def self.total(products)
    products.sum { |product| product["price_in_kopecks"] * product["quantity"] }
  end
end
