import Loki from 'lokijs';


export function initializeDatabase() {
    /* Cette fonction permet de créer la base de données */
    const db = new Loki('time_manager.db', {
        autoload: true,
        autoloadCallback: initializeDatabase,
        autosave: true,
        autosaveInterval: 4000
    });


    function initDatabase() {
        let clocks = db.getCollection('clocks');
        let profiles = db.getCollection('profiles');
        let users = db.getCollection('users');
        
        
        if (!clocks) {
            tasks = db.addCollection('tasks');
        }

        if (!profiles) {
            profiles = db.addCollection('profiles');
        }


        if (!users) {
            users = db.addCollection('users');
        }

        console.log('Base de données crées avec succès')

        // Suvegarde des données de la table users dans le stockage local
        fetch ('http://localhost:4000/api/users') .then(response => response.json())
        .then(data => {

            users.insert(data);
            console.log('API Data saved to LokiJs :', )


            saveDatabase();
        })
        .catch(error => console.error("Error fetching API:", error));

        


    }


    function saveDatabase() {
        db.savedDatabase(function (err) {
            if (err) {
                console.log('Error saving database', err);

            } else {
                
            }
        })
    }


    document.addEventListener('deviceready', function () {
        initDatabase();
    }, false);

}