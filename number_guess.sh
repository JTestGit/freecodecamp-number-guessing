#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Read the username
echo "Enter your username:"
read USERNAME

# search in db for the name
USER_INFO=$($PSQL "SELECT username, games_played, best_score FROM games WHERE username='$USERNAME'")

# function to guess
GUESS_GAME() {
  NUMBER=$(( $RANDOM % 1000 + 1 )) 
  echo "Guess the secret number between 1 and 1000:"
  read USER_GUESS

  COUNT=1
  while [[ $NUMBER != $USER_GUESS ]]; do
    if ! [[ $USER_GUESS =~ ^[0-9]+$ ]]; then
      echo "That is not an integer, guess again:"
    elif [[ $USER_GUESS -lt $NUMBER ]]; then
      echo "It's higher than that, guess again:"
      (( COUNT++ ))
    else
      echo "It's lower than that, guess again:"
      (( COUNT++ ))
    fi
    read USER_GUESS
    
  done

  echo "You guessed it in $COUNT tries. The secret number was $NUMBER. Nice job!"
  $PSQL "UPDATE games SET games_played = games_played + 1 WHERE username='$USERNAME'" > /dev/null
  if [[ $COUNT -lt $BEST_SCORE || $BEST_SCORE -eq 0 ]]; then
      $PSQL "UPDATE games SET best_score=$COUNT WHERE username='$USERNAME'" > /dev/null
  fi
}

#  if user in db
if [[ -z $USER_INFO ]]; then
  $PSQL "INSERT INTO games(username, games_played, best_score) VALUES('$USERNAME', 0, 0)"
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  GUESS_GAME
else
  IFS='|' read USERNAME GAMES_PLAYED BEST_SCORE <<< "$USER_INFO"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_SCORE guesses."
  GUESS_GAME
fi
