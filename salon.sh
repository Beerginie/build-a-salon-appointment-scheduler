#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=salon --tuples-only --no-align -c"

echo -e "\n~~~~~ My Salon ~~~~~\n"
echo -e "\nWelcome to My Salon, how can I help you?\n"

# get available services
AVAILABLE_SERVICES=$($PSQL "SELECT service_id,name FROM services ORDER BY service_id")

SERVICE_MENU(){
  if [[ $1 ]]
    then
      echo -e "\n$1"
  fi

  echo "$AVAILABLE_SERVICES" | while IFS="|" read SERVICE_ID SERVICE_NAME
  do
    echo "$SERVICE_ID) $SERVICE_NAME"
  done

  read SERVICE_ID_SELECTED

# if wrong service
if [[ ! $SERVICE_ID_SELECTED =~ ^[1-5]$ ]]
  then
    SERVICE_MENU "I could not find that service. What would you like today?"

    else
    # ask for phone number
    echo -e "\nWhat's your phone number?"
    read CUSTOMER_PHONE

    # look for customer
    CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")

    # if no customer found
      if [[ -z $CUSTOMER_NAME ]]
        then
        echo -e "\nI don't have a record for that phone number, what's your name?"
        read CUSTOMER_NAME
        # add to customers
        INSERT_CUSTOMER=$($PSQL "INSERT INTO customers(name,phone) VALUES('$CUSTOMER_NAME','$CUSTOMER_PHONE')")
      fi
    
    # ask for time
    echo -e "\nWhat time would you like your cut, $CUSTOMER_NAME?"
    read SERVICE_TIME

# get customer_id
    CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")

# insert appt time
    INSERT_TIME=$($PSQL "INSERT INTO appointments(time,customer_id,service_id) VALUES('$SERVICE_TIME',$CUSTOMER_ID,$SERVICE_ID_SELECTED)")

    SERVICE_NAME_SELECTED=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")

echo -e "\nI have put you down for a $SERVICE_NAME_SELECTED at $SERVICE_TIME, $CUSTOMER_NAME."
fi

}

SERVICE_MENU