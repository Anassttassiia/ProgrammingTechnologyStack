require_relative "errors"

module Battleship
  module Input
    LETTERS = ["A", "B", "C", "D", "E", "F", "G", "H", "I", "J"]

    def self.read_line(text)
      print text
      line = gets
      if line == nil
        return nil
      end
      line.force_encoding("UTF-8").scrub("?").strip
    end

    def self.parse_coordinates(text)
      text = text.upcase
      if text.length < 2 || text.length > 3
        raise InvalidCoordinateError, "введіть букву і число(прикл. A5)"
      end
      col = LETTERS.index(text[0])
      if col == nil
        raise InvalidCoordinateError, "буква від A до J"
      end
      number_text = text[1, 2]
      row = number_text.to_i
      if number_text != row.to_s || row < 1 || row > 10
        raise InvalidCoordinateError, "число від 1 до 10"
      end
      [row - 1, col]
    end
    
    def self.coordinate_text(row, col)
      "#{LETTERS[col]}#{row + 1}"
    end
  end
end
