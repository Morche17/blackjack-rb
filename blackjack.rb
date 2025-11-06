# TODO: No poder colocar decimales o incluírlos

require 'rainbow/refinement'
using Rainbow

# TODO: Que sirva
# Resolver que cuando se tenga 10 y 11 y salga 0 lo dictamine como ganador: RESUELTO
# @note Reciente adición 2024-10-24: apuestas con dineros.

ascii_art = <<EOF
.#####...##.......####....####...##..##..######...####....####...##..##.
.##..##..##......##..##..##..##..##.##.......##..##..##..##..##..##.##..
.#####...##......######..##......####........##..######..##......####...
.##..##..##......##..##..##..##..##.##...##..##..##..##..##..##..##.##..
.#####...######..##..##...####...##..##...####...##..##...####...##..##.
........................................................................
.#####...#####..
.##..##..##..##.
.#####...#####..
.##..##..##..##.
.##..##..#####..
................
EOF

puts "\n" + ascii_art.red

# Mazo de cartas
original_deck = {
  picas: [11, 2, 3, 5, 6, 7, 8, 9, 10, 10, 10].flat_map { |x| [x] * 1 },
  treboles: [11, 2, 3, 5, 6, 7, 8, 9, 10, 10, 10].flat_map { |x| [x] * 1 },
  diamantes: [11, 2, 3, 5, 6, 7, 8, 9, 10, 10, 10].flat_map { |x| [x] * 1 },
  corazones: [11, 2, 3, 5, 6, 7, 8, 9, 10, 10, 10].flat_map { |x| [x] * 1 }
}

# Función para tomar una carta de la matriz y devolverla
def deal_card(deck)
  loop do
    suit = deck.keys.sample
    if deck[suit].any?
      card = deck[suit].sample
      deck[suit].delete_at(deck[suit].index(card))
      return card
    else
      deck.delete(suit)
    end
  end
end

# Función para calcular el puntaje de cartas
def calculate_score(cards)

  # Verificar si es blackjack
  return 0 if cards.sum == 21 and cards.length == 2

  # Convertir el as (11) a 1 si la suma total es mayor a 21
  if cards.include?(11) and cards.sum > 21
    cards[cards.index(11)] = 1
  end

  return cards.sum
end

# Función para las apuestas (y mujerzuelas bueno no)
def place_bet(player_money)
  loop do
    puts "\nTienes #{player_money} monedas. ¿Cuánto apuestas?".cyan
    bet = gets.chomp.to_f
    if bet > 0 and bet <= player_money
      return bet
    else
      puts "Apuesta inválida. Ingresa un monto entre 1 y #{player_money}".red.italic
    end
  end
end

# Más ludopatía (doblar, triplicar o apostar todo)
def additional_bet(player_money, current_bet)
  loop do
    puts "\nTienes #{player_money} monedas. Tu apuesta actual es de #{current_bet}.".yellow.underline
    puts "Elige una opción: 'd' para doblar o 'a' para apostar todo.".cyan.inverse
    decision = gets.chomp.downcase

    case decision
    when 'd'
      additional_bet = current_bet if player_money * 2 >= current_bet * 2
    when 'a'
      additional_bet = player_money
    else
      puts "Entrada inválida, ingresa 'd', 't' o 'a'.".red.italic
      next
    end

    if additional_bet && additional_bet <= player_money
      return additional_bet
    else
      puts "No tienes suficientes monedas para esa apuesta.".red
    end
  end
end

# Con esta función doy oportunidad al jugador para seguir tomando cartas o si quedarse con lo que tiene
def player_decision(deck, user_cards, computer_cards, player_money, current_bet)
  loop do
    puts "\nTus cartas: #{user_cards}, puntaje actual: #{calculate_score(user_cards)}".magenta.underline
    puts "Las cartas de la computadora: #{computer_cards[0]} y carta misteriosa".magenta
    puts "¿Deseas una carta más (s), no más cartas (n), o apostar más (a)?".cyan.inverse
    decision = gets.chomp.downcase

    case decision
    when 's'
      user_cards << deal_card(deck)
      if calculate_score(user_cards) > 21
        puts "Ni modo, siga participando :(".red.underline
        break
      elsif calculate_score(user_cards) == 0 or calculate_score(user_cards) == 21
        puts "\n¡PERFECCIÓN!".green.blink
        break
      end
    when 'n'
      puts "\nTe quedas con estas cartas: #{user_cards}, puntaje: #{calculate_score(user_cards)}".cyan
      break
    when 'a'
      if player_money - current_bet > 0
        player_money -= current_bet
        
        bet = additional_bet(player_money, current_bet)
        
        puts "Te quedan #{player_money - bet} monedas.".yellow
        current_bet += bet
        player_money -= current_bet
        
        return current_bet
      else
        puts "\nNo tienes suficiente dinero para apostar más, empeña algo".red.italic
      end
    else
      puts "Entrada inválida, ingresa 's', 'n' o 'a'.".red.italic
    end
  end
  return 0
end

# Inicialización de las manos
user_cards = []
computer_cards = []

# Determinando al ganador (ignoren las impresiones de pantalla)
def determine_winner(user_score, computer_score, user_cards, computer_cards, player_money, bet)
  if user_score > 21
    puts "Demasiada ambición. Has perdido".yellow
    player_money = bet >= player_money ? 0 : player_money - bet
  elsif computer_score > 21
    puts "Ganaste. La computadora se ha pasado...".yellow
    player_money += bet
  elsif user_score == computer_score
    if user_cards.size < computer_cards.size
      puts "Empate, pero tú tienes menos cartas. ¡Tú ganas!".yellow
      player_money += bet
    elsif user_cards.size > computer_cards.size
      puts "Empate, pero la computadora tiene menos cartas. La computadora gana.".yellow
      player_money = bet >= player_money ? 0 : player_money - bet
    else
      puts "Ni cómo ayudarlos, dense un tiro o lancen una moneda o hagan unas cruzadas. O algo...".yellow
    end
  elsif user_score > computer_score or user_score == 0
    puts "¡Al chingazo, has ganado! 😎🖒".yellow
    player_money += bet
  else
    puts "Computadora gana.".yellow
    player_money = bet >= player_money ? 0 : player_money - bet
  end

  return player_money
end

# ¿Jugar de nuevo?
def play_again?
  puts "¿Quieres jugar otra vez? Escribe 's' para sí o 'n' para no: ".yellow.inverse
  gets.chomp.downcase == 's'
end

# Su aguinaldo
player_money = 1000
computer_money = 1000

# Bucle de juego
loop do
  # Crear una copia del mazo original para la ronda actual
  deck = Marshal.load(Marshal.dump(original_deck))

  puts "\n++++ NUEVA PARTIDA ++++\n".green.blink

  # Inicialización de las manos y el flujo del juego
  user_cards = []
  computer_cards = []

  # Repartir dos cartas a cada jugador
  2.times do
    user_cards << deal_card(deck)
    computer_cards << deal_card(deck)
  end

  # Apuesta inicial
  bet = place_bet(player_money)

  # Decisiones del jugador, usando `deck` en lugar de `cards`
  bet += player_decision(deck, user_cards, computer_cards, player_money, bet)

  # La computadora tomará cartas hasta llegar a 17 puntos
  while calculate_score(computer_cards) < 17
    computer_cards << deal_card(deck)
  end

  # Cálculo de los puntajes
  user_score = calculate_score(user_cards)
  computer_score = calculate_score(computer_cards)

  # Resultados
  puts "\nTus cartas: #{user_cards}, puntaje final: #{user_score}".green.underline
  puts "Cartas de la computadora: #{computer_cards}, puntaje final: #{computer_score}\n".green

  # Y el ganador es...
  player_money = determine_winner(user_score, computer_score, user_cards, computer_cards, player_money, bet)

  # Se enseñan los dineros
  puts "Monedas en tu bolsillo: #{player_money}\n".yellow.italic

  break if player_money <= 0
  break unless play_again?
end

puts "\n++++ FIN DEL JUEGO ++++".red.blink

case
  when player_money == 0
    puts "Has sido embargado de tus pertenencias, ludópata".red
  when player_money > 100
    puts "+∞ social credits".green.bold.blink
  else
    puts ":p".magenta
end

