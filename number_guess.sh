#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"


MAIN_MENU() {
  #generate random number
  SECRET_NUMBER=$((RANDOM % 1000 + 1))
  #create counter
  COUNT=0
  #get username
  echo "Enter your username:"
  read USERNAME
  #check if username in use
  GAMES_PLAYED=$($PSQL "SELECT games_played FROM game_stats WHERE username = '$USERNAME'")
  if [[ -z $GAMES_PLAYED ]]
  then
    #if not in use user name
    echo "Welcome, $USERNAME! It looks like this is your first time here."
    #create "profile"
    INSERT_USERNAME=$($PSQL "INSERT INTO game_stats(username, games_played) VALUES('$USERNAME', 0)")
    #set values
    GAMES_PLAYED=0
    BEST_GAME=1000
  else
    #get best game information
    BEST_GAME=$($PSQL "SELECT best_game FROM game_stats WHERE username = '$USERNAME'")
    echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  fi
  echo "Guess the secret number between 1 and 1000:"
  GUESS_NUMBER
}


GUESS_NUMBER(){
  #check for int
  while true; do
    read GUESSING
    if [[ $GUESSING =~ ^[0-9]+$ ]]; then
      break
    else
      echo "That is not an integer, guess again:"
    fi
  done
  #aument count
  COUNT=$((COUNT + 1))
  #do comparative
  if [[ $GUESSING = $SECRET_NUMBER ]]
  #if is right
  then
    #add other game 
    GAMES_PLAYED=$((GAMES_PLAYED + 1))
    #gretting for get the answer
    echo "You guessed it in $COUNT tries. The secret number was $SECRET_NUMBER. Nice job!"
    #check best game
    if [[ $COUNT -lt $BEST_GAME ]]
    then
      #update best game
      BEST_GAME=$COUNT
    fi 
    #Save new information
    SAVE_INFORMATION=$($PSQL "UPDATE game_stats SET games_played = '$GAMES_PLAYED', best_game = '$BEST_GAME' WHERE username = '$USERNAME'")
  else
    #check if guess is lower
    if [[ $GUESSING -lt $SECRET_NUMBER ]]
    then
      echo "It's higher than that, guess again:"
    #check if guess is higher
    elif [[ $GUESSING -gt $SECRET_NUMBER ]]
    then
      echo "It's lower than that, guess again:"
    fi
    #repit until guess
    GUESS_NUMBER
  fi
}


MAIN_MENU