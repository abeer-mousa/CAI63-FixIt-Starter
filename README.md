# CAI63 FixIt - Classroom Starter
Teacher template only. Contains no milestone form, models, migrations, or authentication solution.

1. Create your own PRIVATE repository from the template.
2. Code > Codespaces > Create codespace on main (2-core).
3. Let the Dev Container finish setup. Node, dependencies and private MySQL are configured.
4. Terminal: npm run check:env
5. Terminal: npm start. Open port 3000 from the Ports panel; keep it PRIVATE.
6. Replace the readiness app with your milestone implementation. Do not commit .env,
   .devcontainer/mysql.env, .mysql-data or actual student/customer identifiers.
7. Save and commit your source, test, export a private DB backup, then stop Codespaces.
   Reopen the SAME Codespace next class; do not delete it until assessment is complete.

If the database has not started, run npm run setup:db, then npm run check:env.
Use the teacher guide. Do not delete .mysql-data or reset passwords blindly.
Local classroom demonstration only; production deployment requires additional security.
