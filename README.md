# How to run this project

To run this project, you will need the following tools available:
- Postgres Database
- DBT
- Tableau

## Step-by-step guide

1. The postgres connection configuration assumes the following parameters:
    - user: `postgres`
    - password: none
    - port: 5432
    - database: `dashlane`
    - schema: `public`
1. Run the two scripts on the `sql` folder on the previously created database. This will load the CSVs into tables.
1. Run `dbt build` command on the terminal.
1. Open the Tableau Workbook available on the `workbooks` folder and, if necessary, edit the connection details.

# Other files in this repository
- In the `workbooks` folder, besides the Tableau workbook you can find a presentation version of the workbook, in case there's a problem with viewing the file in Tableau Desktop.
- The presentation slides can be found in `presentation_slides` directory
- To explore the data, simple SQL queries were used, those are in `exploratory_sql_queries`