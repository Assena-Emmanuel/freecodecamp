#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.
function FILL_TEAMS_TABLE(){
  cat games.csv | while IFS=',' read -r year round winner opponent winner_goals opponent_goals
  do
    if [[ $winner != 'winner' && $opponent != 'opponent' ]]
    then
      winner_exist=$($PSQL "select * from teams where name='$winner';")
      opponent_exist=$($PSQL "select * from teams where name='$opponent';")

      if [[ -z $winner_exist ]]
      then
        $PSQL "insert into teams(name) values('$winner');"
      fi

      if [[ -z $opponent_exist ]]
      then
        $PSQL "insert into teams(name) values('$opponent');"
      fi
    fi
  done
  echo "Teams: $($PSQL "select count(*) from teams;")"
}

FILL_GAMES_TABLE(){
  cat games.csv | while IFS=',' read -r year round winner opponent winner_goals opponent_goals
  do
    if [[ $winner != 'winner' && $opponent != 'opponent' ]]
    then
      winner_exist=$($PSQL "select team_id from teams where name='$winner';")
      opponent_exist=$($PSQL "select team_id from teams where name='$opponent';")

      $PSQL "insert into games( year,round,winner_id,opponent_id,winner_goals,opponent_goals ) values( $year, '$round',$winner_exist, $opponent_exist, $winner_goals, $opponent_goals );"
    fi
  done
  echo "Games: $($PSQL "select count(*) from games;")"
}


FILL_TEAMS_TABLE
FILL_GAMES_TABLE


