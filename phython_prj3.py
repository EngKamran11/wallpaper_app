import random
import string


def generate_password(length):
    characters = (
            string.ascii_uppercase +
            string.ascii_lowercase +
            string.digits +
            string.punctuation
    )

    password = ""

    for i in range(length):
        password += random.choice(characters)

    return password


def check_strength(password):
    upper = False
    lower = False
    digit = False
    special = False

    for char in password:
        if char.isupper():
            upper = True
        elif char.islower():
            lower = True
        elif char.isdigit():
            digit = True
        else:
            special = True

    score = upper + lower + digit + special

    if len(password) < 8:
        return "Weak"

    elif score == 4 and len(password) >= 12:
        return "Strong"

    else:
        return "Medium"


def save_password(password):
    file = open("passwords.txt", "a")
    file.write(password + "\n")
    file.close()


def main():
    print("=" * 50)
    print("ADVANCED RANDOM PASSWORD GENERATOR")
    print("=" * 50)

    while True:
        try:
            length = int(input("\nEnter password length: "))

            if length <= 0:
                print("Length must be greater than zero.")
                continue

            password = generate_password(length)

            print("\nGenerated Password:")
            print(password)

            strength = check_strength(password)
            print("Password Strength:", strength)

            save_password(password)
            print("Password saved successfully.")

            choice = input(
                "\nGenerate another password? (y/n): "
            )

            if choice.lower() != 'y':
                print("\nThank You!")
                break

        except ValueError:
            print("Please enter a valid number.")


main()