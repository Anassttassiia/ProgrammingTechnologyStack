require_relative "errors"
require_relative "input"
require_relative "board"

module Battleship
  class Game
    def initialize
      @player_board = Board.new
      @computer_board = Board.new
      @computer_shots = []
      Board::SIZE.times do |row|
        Board::SIZE.times do |col|
          @computer_shots.push([row, col])
        end
      end
      @computer_shots.shuffle!
    end

    def play
      loop do
        print_boards
        result = player_shot
        if result == :quit
          return :quit
        end
        if @computer_board.all_sunk?
          puts "Ви Виграли!"
          return :win
        end
        computer_shot
        if @player_board.all_sunk?
          puts "Комп'ютер переміг!"
          return :loss
        end
      end
    end

    private

    def player_shot
      loop do
        text = Input.read_line("Ваш постріл (прик. - A5, q — вихід у меню): ")
        if text == nil || text.downcase == "q"
          return :quit
        end
        begin
          cell = Input.parse_coordinates(text)
          result = @computer_board.shoot(cell[0], cell[1])
          puts "Ви: #{text.upcase} — #{result_text(result)}"
          return result
        rescue InvalidCoordinateError, AlreadyShotError => error
          puts "Помилка: #{error.message}"
        end
      end
    end

    def computer_shot
      cell = @computer_shots.pop
      result = @player_board.shoot(cell[0], cell[1])
      puts "Комп'ютер: #{Input.coordinate_text(cell[0], cell[1])} — #{result_text(result)}"
    end
    def result_text(result)
      if result == :miss
        "промах"
      elsif result == :hit
        "попадання"
      else
        "корабель вбито"
      end
    end

    def print_boards
      header = "   " + Input::LETTERS.join(" ")
      puts
      puts "   Ваше поле                  Поле комп'ютера"
      puts header + "    " + header
      Board::SIZE.times do |row|
        number = (row + 1).to_s.rjust(2)
        puts "#{number} #{@player_board.row_text(row, true)}   #{number} #{@computer_board.row_text(row, false)}"
      end
      puts "O — корабель, X — влучання, * — промах, . — невідомо"
    end
  end
end
