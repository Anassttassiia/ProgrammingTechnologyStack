require_relative "errors"
require_relative "input"
require_relative "ship"

module Battleship
  class Board
    SIZE = 10
    SHIP_SIZES = [4, 3, 3, 2, 2, 2, 1, 1, 1, 1]

    def initialize
      @ships = []
      @grid = Array.new(SIZE) { Array.new(SIZE, nil) }
      @shots = Array.new(SIZE) { Array.new(SIZE, false) }
      place_ships
    end

    def shoot(row, col)
      if @shots[row][col]
        raise AlreadyShotError, "у клітинку #{Input.coordinate_text(row, col)} вже стріляли"
      end
      @shots[row][col] = true
      ship = @grid[row][col]
      if ship == nil
        return :miss
      end
      ship.hit
      if ship.sunk?
        return :sunk
      end
      :hit
    end
    def all_sunk?
      @ships.each do |ship|
        if ship.sunk? == false
          return false
        end
      end
      true
    end

    def row_text(row, show_ships)
      text = ""
      SIZE.times do |col|
        ship = @grid[row][col]
        if @shots[row][col] && ship != nil
          text += "X "
        elsif @shots[row][col]
          text += "* "
        elsif ship != nil && show_ships
          text += "O "
        else
          text += ". "
        end
      end
      text
    end

    private

    def place_ships
      SHIP_SIZES.each do |size|
        placed = false
        while placed == false
          row = rand(SIZE)
          col = rand(SIZE)
          horizontal = [true, false].sample
          cells = []
          size.times do |i|
            if horizontal
              cells.push([row, col + i])
            else
              cells.push([row + i, col])
            end
          end
          if can_place?(cells)
            ship = Ship.new(cells)
            @ships.push(ship)
            cells.each do |cell|
              @grid[cell[0]][cell[1]] = ship
            end
            placed = true
          end
        end
      end
    end

    def can_place?(cells)
      cells.each do |cell|
        row = cell[0]
        col = cell[1]
        if row >= SIZE || col >= SIZE
          return false
        end
        (row - 1..row + 1).each do |r|
          (col - 1..col + 1).each do |c|
            if r >= 0 && r < SIZE && c >= 0 && c < SIZE && @grid[r][c] != nil
              return false
            end
          end
        end
      end
      true
    end
  end
end
