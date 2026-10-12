=begin
2. Гра: Вгадай число
Умова:
Комп'ютер загадує число від 1 до 100.
Користувач вводить припущення.
Програма підказує: «більше», «менше», або «вгадано» — поки не вгадає.
Розширення:
Рахуйте кількість спроб
Додайте метод play_game для запуску гри
=end

def play_game
someRendom = rand(1..100)
counts = 0

loop do
puts"Your number:"
enteredUser = gets.to_i
counts +=1

if enteredUser == someRendom 
    puts"You Win. Count:#{counts}"
    break
elsif enteredUser > someRendom
    puts"Your number bigger then need. Count:#{counts}"
elsif enteredUser < someRendom
    puts"Your number smoller then need. Count:#{counts}"
end
end
end

play_game
