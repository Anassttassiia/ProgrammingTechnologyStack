=begin
3. Камінь, ножиці, папір
Камінь
Вибір комп'ютера: Ножиці
Програма повинна визначити результат раунду та вивести відповідне повідомлення:
Ви перемогли!
або:
Комп'ютер переміг!
або:
Нічия!
Підрахунок результатів
Програма повинна вести рахунок протягом усієї гри.
Необхідно зберігати:
кількість перемог користувача;
кількість перемог комп’ютера;
кількість нічиїх;
загальну кількість зіграних раундів.
Після кожного раунду виводити поточну статистику.
=end

def play_game 
    someRendom = ["колодець", "ножиці", "папір"]
    myCount = 0
    computerCount = 0
    tied = 0
    rounds = 0

    loop do
    puts "Enter: "
    enteredUser = gets.downcase.chomp
     break if enteredUser == "1"

    rendomValue = someRendom.sample
    puts "Компю'тер: #{rendomValue}"
    rounds += 1

    if enteredUser == rendomValue 
        tied += 1
        puts"Нічия!. Я: #{myCount}, Комп'ютер: #{computerCount}, Нічия: #{tied}, Раунд: #{rounds}"
    elsif (enteredUser == "колодець" && rendomValue == "ножиці") ||
        (enteredUser == "ножиці" && rendomValue == "папір") ||
        (enteredUser == "папір" && rendomValue == "колодець")
    myCount += 1
    puts "Ви перемогли!. Я: #{myCount}, Комп'ютер: #{computerCount}, Нічия: #{tied}, Раунд: #{rounds}"
else
    computerCount += 1
    puts "Комп'ютер переміг!. Я: #{myCount}, Комп'ютер: #{computerCount}, Нічия: #{tied}, Раунд: #{rounds}"
end
end
end
    
play_game
