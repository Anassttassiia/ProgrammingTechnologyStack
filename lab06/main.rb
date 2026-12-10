=begin
Лабороторна робота
Розробити консольний застосунок на Ruby для аналізу успішності студентів. Дані про студентів та їхні оцінки повинні зберігатися у CSV-файлі.

 Основні вимоги:
Зчитування інформації про студентів із CSV-файлу (ім'я, предмет, оцінка від 0 до 100).

Виведення списку всіх студентів та їхніх оцінок.

Розрахунок середнього балу для кожного студента.

Визначення студентів із найвищим та найнижчим середнім балом.

Розрахунок середнього балу за кожним предметом.

Пошук студента за іменем.

Формування статистичного звіту та його збереження у файлі report.txt.

Реалізація інтерактивного консольного меню.


 Приклад вхідних даних:
name,subject,grade
Ivan,Math,85
Maria,Math,92
Ivan,Physics,78
Maria,Physics,95
Oleg,Math,65
Oleg,Physics,70

Технічні вимоги:

Використання стандартної бібліотеки CSV.

Розділення логіки програми на методи.

Обробка винятків за допомогою begin/rescue.

Валідація вхідних даних.

Обробка ситуацій, коли файл відсутній, порожній або містить некоректні дані.

Зрозуміла структура та читабельність коду.

Реалізувати можливість додавання, редагування та видалення оцінок через консольне меню зі збереженням змін у CSV-файлі.
=end

require "csv"
FILE_NAME = File.join(__dir__, "students.csv")
REPORT_NAME = File.join(__dir__, "report.txt")
HEADERS = ["name", "subject", "grade"]

class ValidationError < StandardError
end

def ask(text)
  print text
  line = gets
  if line == nil
    exit
  end
  line.force_encoding("UTF-8").scrub("?").strip
end

def only_digits(text)
  if text == ""
    return false
  end
  text.each_char do |char|
    if char < "0" || char > "9"
      return false
    end
  end
  true
end

def check_text(value, what)
  text = value.to_s.strip
  if text == ""
    raise ValidationError, "#{what} не повинен бути порожнім"
  end
  text
end

def check_grade(value)
  text = value.to_s.strip
  if !only_digits(text)
    raise ValidationError, "оцінка - ціле число"
  end
  grade = text.to_i
  if grade > 100
    raise ValidationError, "оцінка - від 0 до 100"
  end
  grade
end

def load_records
  records = []

  if !File.exist?(FILE_NAME)
    puts "файл не знайдено"
    return records
  end

  text = File.read(FILE_NAME, encoding: "bom|utf-8")
  if text.strip == ""
    puts "файл порожній"
    return records
  end

  table = CSV.parse(text, headers: true)
  if table.headers != HEADERS
    puts "помилка. перший рядок у файлі має бути name, subject, grade"
    puts "файл не змінено"
    exit 1
  end

  skipped = 0
  line = 2
  table.each do |row|
    if row["name"] == nil && row["subject"] == nil && row["grade"] == nil
      line += 1
      next
    end
    begin
      record = {
        "name" => check_text(row["name"], "ім'я"),
        "subject" => check_text(row["subject"], "предмет"),
        "grade" => check_grade(row["grade"])
      }
      records.push(record)
    rescue ValidationError => error
      puts "рядок #{line} пропущено #{error.message}"
      skipped += 1
    end
    line += 1
  end

  if skipped > 0
    puts "некоректні рядки #{skipped}, зміни будуть видалені"
  end
  records
rescue CSV::MalformedCSVError => error
  puts "помилка. файл пошкоджений #{error.message}"
  puts "файл не змінено"
  exit 1
rescue SystemCallError => error
  puts "помилка. не вдалося прочитати файл #{error.message}"
  exit 1
end

def save_records(records)
  CSV.open(FILE_NAME, "w") do |csv|
    csv << HEADERS
    records.each do |record|
      csv << [record["name"], record["subject"], record["grade"]]
    end
  end
  true
rescue SystemCallError => error
  puts "не вдалося зберегти файл #{error.message}. зміни скасовано"
  false
end

def averages_by(records, key)
  sums = {}
  counts = {}
  records.each do |record|
    value = record[key]
    if sums[value] == nil
      sums[value] = 0
      counts[value] = 0
    end
    sums[value] += record["grade"]
    counts[value] += 1
  end

  averages = {}
  sums.each do |value, sum|
    averages[value] = (sum.to_f / counts[value]).round(2)
  end
  averages
end

def names_with(averages, target)
  names = []
  averages.each do |name, average|
    if average == target
      names.push(name)
    end
  end
  names
end

def best_and_worst(averages)
  best = nil
  worst = nil
  averages.each do |name, average|
    if best == nil || average > best
      best = average
    end
    if worst == nil || average < worst
      worst = average
    end
  end
  [best, worst]
end

def print_records(records)
  if records.empty?
    puts "оцінок немає"
    return
  end
  puts "№   | Ім'я         | Предмет      | Оцінка"
  number = 1
  records.each do |record|
    puts "#{number.to_s.ljust(3)} | #{record['name'].ljust(12)} | #{record['subject'].ljust(12)} | #{record['grade']}"
    number += 1
  end
end

def print_averages(averages, title)
  if averages.empty?
    puts "даних немає"
    return
  end
  puts title
  averages.each do |name, average|
    puts "  #{name.ljust(12)} #{average}"
  end
end

def show_best_and_worst(records)
  averages = averages_by(records, "name")
  if averages.empty?
    puts "даних немає"
    return
  end
  result = best_and_worst(averages)
  puts "найвищий серед. бал: #{result[0]} - #{names_with(averages, result[0]).join(', ')}"
  puts "найнижчий серед. бал: #{result[1]} - #{names_with(averages, result[1]).join(', ')}"
end

def find_student(records)
  name = check_text(ask("ім'я: "), "ім'я")
  found = []
  records.each do |record|
    if record["name"].downcase == name.downcase
      found.push(record)
    end
  end

  if found.empty?
    puts "студента #{name} не знайдено"
    return
  end

  puts "оцінки #{found[0]['name']}:"
  sum = 0
  found.each do |record|
    puts "  #{record['subject'].ljust(12)} #{record['grade']}"
    sum += record["grade"]
  end
  puts "серед. бал: #{(sum.to_f / found.size).round(2)}"
end

def make_report(records)
  lines = []
  lines.push("Звіт успішністі студентів")
  lines.push("дата: #{Time.now.strftime('%Y-%m-%d %H:%M')}")
  lines.push("")

  if records.empty?
    lines.push("даних немає")
  else
    students = averages_by(records, "name")
    subjects = averages_by(records, "subject")
    result = best_and_worst(students)

    lines.push("кількість оцінок: #{records.size}")
    lines.push("кількість студентів: #{students.size}")
    lines.push("")
    lines.push("середній бал:")
    students.each do |name, average|
      lines.push("  #{name.ljust(12)} #{average}")
    end
    lines.push("")
    lines.push("найвищий середній бал: #{result[0]} - #{names_with(students, result[0]).join(', ')}")
    lines.push("найнижчий середній бал: #{result[1]} - #{names_with(students, result[1]).join(', ')}")
    lines.push("")
    lines.push("середній бал за предметами:")
    subjects.each do |subject, average|
      lines.push("  #{subject.ljust(12)} #{average}")
    end
  end

  File.write(REPORT_NAME, lines.join("\n") + "\n")
  puts lines.join("\n")
  puts
  puts "звіт збережено"
rescue SystemCallError => error
  puts "не вдалося зберегти звіт #{error.message}"
end

def ask_index(records)
  if records.empty?
    raise ValidationError, "список оцінок порожній"
  end
  print_records(records)
  text = ask("№ запису: ")
  if !only_digits(text)
    raise ValidationError, "номер - ціле число"
  end
  number = text.to_i
  if number < 1 || number > records.size
    raise ValidationError, "запис № #{number} немає"
  end
  number - 1
end

def add_grade(records)
  name = check_text(ask("ім'я: "), "ім'я")
  subject = check_text(ask("предмет: "), "предмет")
  grade = check_grade(ask("оцінка: "))

  records.push({ "name" => name, "subject" => subject, "grade" => grade })
  if save_records(records)
    puts "додано"
  else
    records.pop
  end
end

def edit_grade(records)
  index = ask_index(records)
  record = records[index]
  puts "#{record['name']}, #{record['subject']}, #{record['grade']}"
  new_grade = check_grade(ask("нова оцінка: "))

  old_grade = record["grade"]
  record["grade"] = new_grade
  if save_records(records)
    puts "змінено"
  else
    record["grade"] = old_grade
  end
end

def delete_grade(records)
  index = ask_index(records)
  record = records[index]
  answer = ask("видалити #{record['name']}, #{record['subject']}, #{record['grade']}? (y/n): ").downcase
  if answer != "y"
    puts "скасовано"
    return
  end

  records.delete_at(index)
  if save_records(records)
    puts "видалено"
  else
    records.insert(index, record)
  end
end

records = load_records

begin
  loop do
    puts
    puts "успішність студентів"
    puts "1 — студенти та оцінки"
    puts "2 — середні бали"
    puts "3 — найвищий і найнижчий середній бал"
    puts "4 — середній бал за предметами"
    puts "5 — пошук студента"
    puts "6 — звіт"
    puts "7 — додати оцінку"
    puts "8 — редагувати оцінку"
    puts "9 — видалити оцінку"
    puts "0 — вихід"
    choice = ask("вибір: ")

    begin
      if choice == "1"
        print_records(records)
      elsif choice == "2"
        print_averages(averages_by(records, "name"), "середній бал студентів:")
      elsif choice == "3"
        show_best_and_worst(records)
      elsif choice == "4"
        print_averages(averages_by(records, "subject"), "середній бал за предметами:")
      elsif choice == "5"
        find_student(records)
      elsif choice == "6"
        make_report(records)
      elsif choice == "7"
        add_grade(records)
      elsif choice == "8"
        edit_grade(records)
      elsif choice == "9"
        delete_grade(records)
      elsif choice == "0"
        break
      else
        puts "від 0 до 9"
      end
    rescue ValidationError => error
      puts "помилка #{error.message}"
    end
  end
rescue Interrupt
end
