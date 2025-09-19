# Okaner - Money Expense Tracker

## Overview

Okaner is a money expense tracker app that helps users keep track of their expenses and manage their finances.

## Requirements
- A user can input their expenses and income
    - There's two types of expenses and income: fixed and on-demand
        - Fixed expenses and income are those that are recurring and have a fixed amount
            - A user can define the frequency of the fixed expense/income (daily, weekly, monthly, and yearly)
            - By default, the frequency is set to monthly
            - A user can define the amount of the fixed expense/income
        - On-demand expenses and income are those that are not recurring and have a variable amount
            - A user can define the amount of the on-demand expense/income
    - A user must assign a category tag to the expense/income
        - The app gives a list of default pre-defined expense/income categories (Transportation, Eat Out, Grocery, Medical, Friends, Beauty, Shopping, Learning)
        - A user can add and remove their own expense/income categories
        - A user can remove pre-defined expense/income categories
    - A user can input the description of the expense/income (what the expense/income is for)
    - A user can edit the expense/income
    - A user can delete the expense/income

- A user must input a saving amount goal of a month (e.g. 300,000 JPY)
    - A user can edit the monthly saving amount
    - A user can delete the monthly saving amount

- A user can see a statistical graph based on their income and expenses
    - On the x-axis, it shows the time scope (days in a month)
    - On the y-axis, it shows the amount of money
    - The graph shows the following three things
        - A blue bar graph of a daily expense total
        - A gray dotted line graph of the total amount of money a user can spend by the day of the month to save up the monthly saving goal (If a user wants to save up 300,000 JPY in a month with 30 days and the user's income in the month is 500,000 JPY, it's 6,666 JPY per day because (500,000 - 300,000) / 30 = 6,666). It must be a straight line graph.
        - A red line graph of the total amount of money a user has actually spent by the day of the month

- A user sees four pages
    - A page to input their fixed expenses and income
    - A page to input their on-demand expenses and income
    - A page to see the statistical graph
    - A page to see the history of expenses and income

## Technical Specification
- Programming Language: Swift
- SwiftUI and SwiftData 

### Platform
- The app is for iPhone

### Design Patterns
- Model-View-ViewModel (MVVM)
- Clean Architecture

### Documentations
- This codebase is going to be a Swift iOS development newbies as well. Please write clear and concise comments and documentations for easier understanding.
