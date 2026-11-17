require "json"

module Battleship
  class Statistics
    FILE_NAME = "stats.json"

    def initialize
      @wins = 0
      @losses = 0
      load
    end

    def add_win
      @wins += 1
      save
    end

    def add_loss
      @losses += 1
      save
    end

    def show
      puts "Перемог: #{@wins}, програшів: #{@losses}"
    end

    private

    def load
      if File.exist?(FILE_NAME)
        data = JSON.parse(File.read(FILE_NAME))
        @wins = data["wins"].to_i
        @losses = data["losses"].to_i
      end
    rescue JSON::ParserError
      puts "Файл статистики пошкоджено, починаємо з 0"
    end

    def save
      File.write(FILE_NAME, JSON.generate({ "wins" => @wins, "losses" => @losses }))
    end
  end
end
