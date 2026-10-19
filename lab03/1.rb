=begin
Практичне завдання: Гра «Судоку»
Опис завдання
Розробити консольну гру «Судоку» з полем 4×4, розділеним на чотири блоки 2×2. Частина клітинок містить початкові числа, решту заповнює гравець.

Правила:
У кожному рядку мають бути числа від 1 до 4 без повторень.
У кожному стовпці числа не повторюються.
У кожному блоці 2×2 числа не повторюються.
Початкові числа змінювати заборонено.
Перемога — правильне заповнення всього поля.

Функціональні вимоги
Програма повинна:
Відображати поле в консолі (. або 0 — порожня клітинка).
Дозволяти вибрати рядок, стовпець і число.
Перевіряти правильність ходу за правилами гри.
Забороняти зміну початкових чисел.
Обробляти некоректне введення та повідомляти про помилки.
Перевіряти перемогу після кожного ходу.
Дозволяти достроково завершити гру.

Технічні вимоги
Використати двовимірний масив для поля.
Розділити логіку на окремі методи.
Використовувати консольне введення та виведення.
Не використовувати сторонні бібліотеки.
Початкове поле задати в коді з коректним розв'язком.
=end

def create_board
    [
      [1, 0, 0, 4],
      [0, 4, 1, 0],
      [2, 0, 0, 3],
      [0, 3, 0, 0]
    ]
  end
  
  def create_fixed(board)
    fixed = []
    row = 0
    while row < 4
      line = []
      col = 0
      while col < 4
        if board[row][col] != 0
          line.push(true)
        else
          line.push(false)
        end
        col += 1
      end
      fixed.push(line)
      row += 1
    end
    fixed
  end
  
  def print_board(board)
    puts
    puts "   1  2   3  4"
    puts "  -------------"
    row = 0
    while row < 4
      line = "#{row + 1} | "
      col = 0
      while col < 4
        if board[row][col] == 0
          line += ". "
        else
          line += "#{board[row][col]} "
        end
        if col == 1
          line += "| "
        end
        col += 1
      end
      line += "|"
      puts line
      if row == 1 || row == 3
        puts "  -------------"
      end
      row += 1
    end
    puts
  end
  
  def read_number(text, min)
    loop do
      print text
      input = gets
      return nil if input == nil
  
      input = input.chomp.strip.downcase
      return nil if input == "q"
  
      number = input.to_i
      if input == number.to_s && number >= min && number <= 4
        return number
      end
  
      puts "Введіть число від #{min} до 4 або q - вихід"
    end
  end
  
  def in_row(board, row, col, number)
    c = 0
    while c < 4
      if c != col && board[row][c] == number
        return true
      end
      c += 1
    end
    false
  end
  
  def in_column(board, row, col, number)
    r = 0
    while r < 4
      if r != row && board[r][col] == number
        return true
      end
      r += 1
    end
    false
  end
  
  def in_block(board, row, col, number)
    start_row = (row / 2) * 2
    start_col = (col / 2) * 2
  
    r = start_row
    while r < start_row + 2
      c = start_col
      while c < start_col + 2
        if (r != row || c != col) && board[r][c] == number
          return true
        end
        c += 1
      end
      r += 1
    end
    false
  end
  
  def check_move(board, fixed, row, col, number)
    if fixed[row][col]
      return "Клітинку змінювати не можна - початково задане число"
    end
    if number == 0
      return ""
    end
    if in_row(board, row, col, number)
      return "#{number} вже є в рядку #{row + 1}"
    end
    if in_column(board, row, col, number)
      return "#{number} вже є в стовпці #{col + 1}"
    end
    if in_block(board, row, col, number)
      return "#{number} вже є в блоці 2х2"
    end
    ""
  end
  
  def is_win(board)
    row = 0
    while row < 4
      col = 0
      while col < 4
        if board[row][col] == 0
          return false
        end
        col += 1
      end
      row += 1
    end
    true
  end
  
  def play_game
    board = create_board
    fixed = create_fixed(board)
    moves = 0
  
    loop do
      print_board(board)
  
      row = read_number("Рядок (1-4, q - вихід): ", 1)
      break if row == nil
      col = read_number("Стовпець (1-4): ", 1)
      break if col == nil
      number = read_number("Число (1-4, 0 — стерти): ", 0)
      break if number == nil
  
      row -= 1
      col -= 1
  
      error = check_move(board, fixed, row, col, number)
      if error != ""
        puts "Помилка: #{error}"
        next
      end
  
      board[row][col] = number
      moves += 1
  
      if is_win(board)
        print_board(board)
        puts "Перемога! Ходів: #{moves}"
        return
      end
    end
  
    puts "Завершено"
  end
  
  play_game