=begin
Розробіть консольну програму ExpenseTracker, яка дозволяє вести облік витрат, імпортувати записи з JSON-файлів та переглядати статистику.
Програма повинна коректно реагувати на помилки користувача й некоректні дані, зберігаючи вже наявні записи.

Основні можливості
Реалізуйте меню з такими діями:
додавання витрати;
перегляд усіх витрат;
фільтрація за категорією та періодом;
видалення витрати за ідентифікатором із підтвердженням;
перегляд статистики;
імпорт витрат із JSON-файла;
завершення роботи.

Після неправильної команди або некоректного введення програма повинна показати зрозуміле повідомлення й повернути користувача до відповідного меню.

Структура запису
Кожна витрата має такі поля:
Поле ----- Вимоги
id.  ----  Унікальний додатний цілий ідентифікатор
date ----  Реальна календарна дата у форматі YYYY-MM-DD
amount_in_kopecks ---- Додатне ціле число копійок
category ----  Одна з категорій: food, transport, study, entertainment, other
description ---- Непорожній текст до 200 символів після видалення крайніх пробілів
Під час ручного додавання програма генерує ідентифікатор сама. Після імпорту новий ідентифікатор не повинен конфліктувати з наявними.
Для спрощення вводьте суму цілим числом копійок, а в таблицях показуйте гривні з двома цифрами після крапки. Наприклад, 12550 - 125.50 грн.

Збереження даних
Зберігайте записи в локальному JSON-файлі. Під час наступного запуску програма повинна відновити їх.
Передбачте різну поведінку для таких ситуацій: Файл відсутній: початок роботи з порожнім списком. Файл містить []: коректний порожній список. Файл порожній, пошкоджений або містить некоректні записи: повідомлення про проблему та завершення запуску без перезаписування файла. Зміни записуються після успішного додавання, видалення або імпорту. Якщо збереження не вдалося, не повідомляйте про успіх. Поверніть стан у пам’яті до попереднього або завершіть роботу з явним повідомленням про незбережені зміни.
Статистика та перегляд

Виводьте витрати таблицею, відсортованою за датою, а для однакових дат — за id.

Реалізуйте:
загальну суму витрат;

суму за кожною категорією;

найбільшу витрату; якщо таких кілька — покажіть усі;

суму за заданий період включно з обома датами.

Початкова дата періоду не може бути пізнішою за кінцеву. Для порожнього результату покажіть зрозуміле повідомлення та нульову суму.
=end

require "json"
require "date"

module ExpenseTracker
  CATEGORIES = ["food", "transport", "study", "entertainment", "other"]
  FILE_NAME = File.join(__dir__, "expenses.json")

  class ValidationError < StandardError
  end

  class StorageError < StandardError
  end

  def self.only_digits(text)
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

  def self.check_date(value)
    if !value.is_a?(String) || value.length != 10 || value[4] != "-" || value[7] != "-"
      raise ValidationError, "формат дати YYYY-MM-DD"
    end
    year = value[0, 4]
    month = value[5, 2]
    day = value[8, 2]
    if !only_digits(year) || !only_digits(month) || !only_digits(day)
      raise ValidationError, "формат дати YYYY-MM-DD"
    end
    if !Date.valid_date?(year.to_i, month.to_i, day.to_i)
      raise ValidationError, "#{value} не існує"
    end
    value
  end

  def self.check_amount(value)
    if !value.is_a?(Integer) || value <= 0
      raise ValidationError, "сума має бути додатним цілим числом"
    end
    value
  end

  def self.check_category(value)
    if !CATEGORIES.include?(value)
      raise ValidationError, "категорія має бути з: #{CATEGORIES.join(', ')}"
    end
    value
  end

  def self.check_description(value)
    if !value.is_a?(String)
      raise ValidationError, "опис текстом"
    end
    text = value.strip
    if text == "" || text.length > 200
      raise ValidationError, "опис до 200 сим."
    end
    text
  end

  def self.check_record(record, number, with_id)
    if !record.is_a?(Hash)
      raise ValidationError, "запис #{number} має бути об'єктом"
    end

    expense = {}
    begin
      if with_id
        if !record["id"].is_a?(Integer) || record["id"] <= 0
          raise ValidationError, "id додатне ціле число"
        end
        expense["id"] = record["id"]
      end
      expense["date"] = check_date(record["date"])
      expense["amount_in_kopecks"] = check_amount(record["amount_in_kopecks"])
      expense["category"] = check_category(record["category"])
      expense["description"] = check_description(record["description"])
    rescue ValidationError => error
      raise ValidationError, "запис #{number} - #{error.message}"
    end
    expense
  end

  def self.check_list(data, with_id)
    if !data.is_a?(Array)
      raise ValidationError, "у файлі має бути масив записів"
    end

    expenses = []
    i = 0
    while i < data.size
      expenses.push(check_record(data[i], i + 1, with_id))
      i += 1
    end

    if with_id
      ids = []
      expenses.each do |expense|
        if ids.include?(expense["id"])
          raise ValidationError, "id #{expense['id']} повторюється"
        end
        ids.push(expense["id"])
      end
    end
    expenses
  end

  def self.load
    if !File.exist?(FILE_NAME)
      return []
    end

    text = File.read(FILE_NAME, encoding: "UTF-8")
    if text.strip == ""
      raise StorageError, "файл порожній"
    end
    data = JSON.parse(text)
    check_list(data, true)
  rescue JSON::ParserError
    raise StorageError, "файл пошкоджений"
  rescue ValidationError => error
    raise StorageError, "файл з некоректними даними - #{error.message}"
  rescue SystemCallError => error
    raise StorageError, "не вдалося прочитати - #{error.message}"
  end

  def self.save(expenses)
    temp = FILE_NAME + ".tmp"
    File.write(temp, JSON.pretty_generate(expenses))
    File.rename(temp, FILE_NAME)
  rescue SystemCallError => error
    raise StorageError, "не вдалося зберегти файл - #{error.message}"
  end

  def self.import(path, expenses)
    if !File.file?(path)
      raise ValidationError, "файл #{path} не знайдено"
    end
    text = File.read(path, encoding: "UTF-8")
    data = JSON.parse(text)
    imported = check_list(data, false)

    id = next_id(expenses)
    imported.each do |expense|
      expense["id"] = id
      id += 1
    end
    imported
  rescue JSON::ParserError
    raise ValidationError, "файл #{path} містить неправильний JSON"
  rescue SystemCallError => error
    raise ValidationError, "не вдалося прочитати файл #{path} - #{error.message}"
  end

  def self.next_id(expenses)
    max = 0
    expenses.each do |expense|
      if expense["id"] > max
        max = expense["id"]
      end
    end
    max + 1
  end

  def self.money(kopecks)
    hryvnias = kopecks / 100
    rest = kopecks % 100
    rest_text = rest.to_s
    if rest < 10
      rest_text = "0" + rest_text
    end
    "#{hryvnias}.#{rest_text}"
  end

  def self.sorted(expenses)
    expenses.sort_by { |expense| [expense["date"], expense["id"]] }
  end

  def self.total(expenses)
    sum = 0
    expenses.each do |expense|
      sum += expense["amount_in_kopecks"]
    end
    sum
  end

  def self.in_period(expenses, from, to)
    result = []
    expenses.each do |expense|
      if expense["date"] >= from && expense["date"] <= to
        result.push(expense)
      end
    end
    result
  end

  def self.by_category(expenses, category)
    result = []
    expenses.each do |expense|
      if expense["category"] == category
        result.push(expense)
      end
    end
    result
  end

  def self.find_by_id(expenses, id)
    expenses.each do |expense|
      if expense["id"] == id
        return expense
      end
    end
    nil
  end

  def self.largest(expenses)
    max = 0
    expenses.each do |expense|
      if expense["amount_in_kopecks"] > max
        max = expense["amount_in_kopecks"]
      end
    end

    result = []
    expenses.each do |expense|
      if expense["amount_in_kopecks"] == max
        result.push(expense)
      end
    end
    result
  end
end

def ask(text)
  print text
  line = gets
  if line == nil
    exit
  end
  line.force_encoding("UTF-8").scrub("?").strip
end

def ask_number(text)
  input = ask(text)
  if !ExpenseTracker.only_digits(input)
    raise ExpenseTracker::ValidationError, "потрібно ввести ціле число цифрами"
  end
  input.to_i
end

def print_table(expenses)
  if expenses.empty?
    puts "витрат не знайдено. Сума - 0.00 грн"
    return
  end

  puts "ID    | Дата       |  Сума, грн | Категорія     | Опис"
  puts "-" * 70
  ExpenseTracker.sorted(expenses).each do |expense|
    id = expense["id"].to_s.ljust(5)
    amount = ExpenseTracker.money(expense["amount_in_kopecks"]).rjust(10)
    category = expense["category"].ljust(13)
    puts "#{id} | #{expense['date']} | #{amount} | #{category} | #{expense['description']}"
  end
  puts "Разом: #{ExpenseTracker.money(ExpenseTracker.total(expenses))} грн"
end

def ask_period(empty_allowed)
  hint = ""
  if empty_allowed
    hint = " (Enter — без обмеження)"
  end
  from = ask("початкова дата#{hint}: ")
  to = ask("кінцева дата#{hint}: ")

  if empty_allowed && from == ""
    from = "0000-01-01"
  end
  if empty_allowed && to == ""
    to = "9999-12-31"
  end
  ExpenseTracker.check_date(from)
  ExpenseTracker.check_date(to)

  if from > to
    raise ExpenseTracker::ValidationError, "початкова дата не може бути пізнішою за кінцеву"
  end
  [from, to]
end

def save_changes(expenses, backup)
  ExpenseTracker.save(expenses)
  true
rescue ExpenseTracker::StorageError => error
  expenses.replace(backup)
  puts "помилка: #{error.message} змінення скасовано"
  false
end

def add_expense(expenses)
  date = ExpenseTracker.check_date(ask("дата YYYY-MM-DD: "))
  amount = ask_number("сума в копійках: ")
  ExpenseTracker.check_amount(amount)
  category = ask("категорія (#{ExpenseTracker::CATEGORIES.join(', ')}): ").downcase
  ExpenseTracker.check_category(category)
  description = ExpenseTracker.check_description(ask("опис: "))

  backup = expenses.dup
  expense = {
    "id" => ExpenseTracker.next_id(expenses),
    "date" => date,
    "amount_in_kopecks" => amount,
    "category" => category,
    "description" => description
  }
  expenses.push(expense)

  if save_changes(expenses, backup)
    puts "додано (id #{expense['id']})."
  end
end

def filter_expenses(expenses)
  category = ask("категорія: ").downcase
  if category != ""
    ExpenseTracker.check_category(category)
  end
  period = ask_period(true)

  result = ExpenseTracker.in_period(expenses, period[0], period[1])
  if category != ""
    result = ExpenseTracker.by_category(result, category)
  end
  print_table(result)
end

def delete_expense(expenses)
  id = ask_number("id для видалення: ")
  expense = ExpenseTracker.find_by_id(expenses, id)
  if expense == nil
    raise ExpenseTracker::ValidationError, "id немає"
  end

  print_table([expense])
  answer = ask("видалити? (y/n): ").downcase
  if answer != "y"
    puts "скасовано"
    return
  end

  backup = expenses.dup
  expenses.delete(expense)
  if save_changes(expenses, backup)
    puts "видалено"
  end
end

def show_statistics(expenses)
  puts "загальна сума: #{ExpenseTracker.money(ExpenseTracker.total(expenses))} грн"

  puts "за категоріями:"
  ExpenseTracker::CATEGORIES.each do |category|
    items = ExpenseTracker.by_category(expenses, category)
    sum = ExpenseTracker.money(ExpenseTracker.total(items))
    puts "  #{category.ljust(13)} #{sum.rjust(10)} грн"
  end

  if expenses.empty?
    puts "найбільша витрата: витрат немає"
  else
    puts "найбільша витрата:"
    print_table(ExpenseTracker.largest(expenses))
  end

  puts "сума за період:"
  period = ask_period(false)
  items = ExpenseTracker.in_period(expenses, period[0], period[1])
  if items.empty?
    puts "витрат немає"
  end
  puts "сума з #{period[0]} по #{period[1]}: #{ExpenseTracker.money(ExpenseTracker.total(items))} грн"
end

def import_expenses(expenses)
  path = ask("шлях до JSON-файла: ")
  imported = ExpenseTracker.import(path, expenses)

  backup = expenses.dup
  expenses.concat(imported)
  if save_changes(expenses, backup)
    puts "імпортовано: #{imported.size}."
  end
end

begin
  expenses = ExpenseTracker.load
rescue ExpenseTracker::StorageError => error
  puts "помилка: #{error.message}"
  puts "файл не змінено"
  exit 1
end

begin
  loop do
    puts
    puts "ExpenseTracker"
    puts "1 — додати"
    puts "2 — перегляд витрат"
    puts "3 — фільтр за катег. та період"
    puts "4 — видалити"
    puts "5 — статистика"
    puts "6 — імпорт"
    puts "7 — вихід"
    choice = ask("вибір: ")

    begin
      if choice == "1"
        add_expense(expenses)
      elsif choice == "2"
        print_table(expenses)
      elsif choice == "3"
        filter_expenses(expenses)
      elsif choice == "4"
        delete_expense(expenses)
      elsif choice == "5"
        show_statistics(expenses)
      elsif choice == "6"
        import_expenses(expenses)
      elsif choice == "7"
        break
      else
        puts "від 1 до 7"
      end
    rescue ExpenseTracker::ValidationError => error
      puts "помилка: #{error.message}"
    end
  end
rescue Interrupt
  puts "завершено"
end