=begin
Написати програму яка приймає на вхід "пиріг з родзинками"
```
cake = 
  ........
  ..o.....
  ...o....
  ........
// o це родзинки
Нам потрібно рівно розрізати пиріг на n маленьких прямокутних шматочків так, щоб у кожному маленькому пирізі була 1 родзинка. n не є аргументом, ця кількість родзинок усередині торта
cake = 
  ........
  ..o.....
  ...o....
  ........
 
Результат ось такий масив
  [
     ........
     ..o.....
  ,
     ...o....
     ........
  ]
Кількість родзинок завжди більше 1 та менше 10.
Якщо рішень кілька, виберіть те, що має найбільшу ширину першого елемента масиву.
Поступово розрізати на n частин, що означає однакову площу. Але їхня форма може бути різною.
Кожен шматок торта має бути прямокутним.

---
Приклади
пиріг =
  .о......
  ......о.
  ....о...
  ..о.....

У цьому прикладі ми можемо знайти три рішення:
рішення 1 (горизонтальне різання):
  [
    .о...... //шматок 1
  ,
    ......о. //шматок 2
  ,
    ....о... //шматок 3
  ,
    ..о..... //шматок 4
  ]

рішення 2 (вертикальне різання):
  [
    .о //шматок 1
    ..
    ..
    ..
  ,
    .. //шт. 2
    ..
    ..
    о.
  ,
    .. //шт. 3
    ..
    о.
    ..
  ,
    .. //шт. 4
    о.
    ..
    ..
  ]
  
рішення 3 
  [
    .о.. //шт. 1
    ....
  ,
    .... //шт. 2
    ..о.
  ,
    .... //шт. 3
    ..о.
  ,
    о... //шт. 4
    ....
  ]

нам потрібно вибрати рішення 1 як результат
Приклад різних форм:
торт =
  .о.о....
  ........
  ....о...
  ........
  ..... о..
  ........

результат має бути:
  [
    .o // штук 1
    ..
    ..
    ..
    ..
    ..
  ,
    .о.... //шт. 2
    ......
  ,
    ..о... //шт. 3
    ......
  ,
    ...о.. //шт. 4
    ......
  ]
Хоча вони мають різну форму,
вони мають однакову площу (2 х 6 = 12 и 6 х 2 = 12).
```
=end

def find_free_cell(used)
  row = 0
  while row < used.size
    col = 0
    while col < used[row].size
      if used[row][col] == false
        return [row, col]
      end
      col += 1
    end
    row += 1
  end
  nil
end

def can_cut(cake, used, row, col, width, height)
  if row + height > cake.size || col + width > cake[0].size
    return false
  end

  raisins = 0
  r = row
  while r < row + height
    c = col
    while c < col + width
      if used[r][c] == true
        return false
      end
      if cake[r][c] == "o"
        raisins += 1
      end
      c += 1
    end
    r += 1
  end
  raisins == 1
end

def set_cells(used, row, col, width, height, value)
  r = row
  while r < row + height
    c = col
    while c < col + width
      used[r][c] = value
      c += 1
    end
    r += 1
  end
end

def make_piece(cake, row, col, width, height)
  piece = []
  r = row
  while r < row + height
    line = ""
    c = col
    while c < col + width
      line += cake[r][c]
      c += 1
    end
    piece.push(line)
    r += 1
  end
  piece
end

def fill(cake, used, area, pieces)
  start = find_free_cell(used)
  if start == nil
    return true 
  end

  row = start[0]
  col = start[1]

  width = area
  while width >= 1
    if area % width == 0
      height = area / width

      if can_cut(cake, used, row, col, width, height)
        set_cells(used, row, col, width, height, true)
        pieces.push(make_piece(cake, row, col, width, height))

        if fill(cake, used, area, pieces)
          return true
        end

        pieces.pop
        set_cells(used, row, col, width, height, false)
      end
    end
    width -= 1
  end
  false
end

def cut_cake(cake)
  rows = cake.size
  cols = cake[0].size
  raisins = 0
  cake.each do |line|
    line.each_char do |cell|
      if cell == "o"
        raisins += 1
      end
    end
  end

  total = rows * cols
  if raisins == 0 || total % raisins != 0
    return []
  end
  area = total / raisins

  used = []
  rows.times do
    line = []
    cols.times do
      line.push(false)
    end
    used.push(line)
  end

  pieces = []
  if fill(cake, used, area, pieces)
    pieces
  else
    []
  end
end

def print_result(pieces)
  if pieces.empty?
    puts "Розрізати пиріг неможливо"
    return
  end

  puts "["
  number = 0
  pieces.each do |piece|
    if number > 0
      puts ","
    end
    piece.each do |line|
      puts "  #{line}"
    end
    number += 1
  end
  puts "]"
end

puts "cake = "
cake = []
loop do
  line = gets
  break if line == nil

  line = line.chomp.strip
  break if line == ""

  cake.push(line)
end

if cake.empty?
  puts "Пиріг порожній"
else
  print_result(cut_cake(cake))
end