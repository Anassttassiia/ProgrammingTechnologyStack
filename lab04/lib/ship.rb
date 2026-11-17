module Battleship
  class Ship
    attr_reader :cells

    def initialize(cells)
      @cells = cells
      @hits = 0
    end

    def hit
      @hits += 1
    end
    
    def sunk?
      @hits == @cells.size
    end
  end
end
