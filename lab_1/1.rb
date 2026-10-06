=begin
1. Завдання:
Користувач вводить рядок тексту.
Напишіть метод word_stats(text) який:
підрахує кількість слів
знайде найдовше слово
підрахує кількість унікальних слів (без урахування регістру)
Приклад:
text = ""
# → 7 слів, найдовше: powerful, унікальних: 5
=end 


def word_stats(text)
    words = text.split                               
    wordCount = words.size                         
    longest = words.max_by{|word|word.length}              
    uniqueCount = words.map{|word|word.downcase}.uniq.size   
  
    puts "#{wordCount} слів, найдовше: #{longest}, унікальних: #{uniqueCount}"
  end
  
  puts "Text:"
  textFromUser = gets.chomp
  word_stats(textFromUser)
