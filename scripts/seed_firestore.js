// Script para inicializar proyectos de ejemplo en Firestore
const { initializeApp, cert } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');
const serviceAccount = require('../android/app/google-services.json');

initializeApp({
  credential: cert(serviceAccount)
});

const db = getFirestore();

async function seedProjects() {
  const projects = [
    {
      id: 'devstack-app',
      name: 'DevStack App',
      description: 'Aplicación principal de gestión de tareas',
      members: ['demo-user-id'], // Se actualizará cuando el usuario inicie sesión
      sprintDurationDays: 14,
      velocityHistory: [],
      createdAt: new Date()
    },
    {
      id: 'backend-api',
      name: 'Backend API',
      description: 'API REST con Node.js y Express',
      members: ['demo-user-id'],
      sprintDurationDays: 14,
      velocityHistory: [],
      createdAt: new Date(Date.now() - 7 * 24 * 60 * 60 * 1000)
    }
  ];

  console.log('Creating sample projects in Firestore...\n');

  for (const project of projects) {
    try {
      await db.collection('projects').doc(project.id).set({
        ...project,
        createdAt: require('firebase-admin/firestore').Timestamp.fromDate(project.createdAt)
      });
      console.log(`✓ Created project: ${project.name} (${project.id})`);
    } catch (error) {
      console.error(`✗ Error creating project ${project.name}:`, error.message);
    }
  }

  console.log('\nDone! Sample projects created.');
  console.log('\nNote: Update the members array with actual user IDs after login.');
  console.log('For now, you can test by adding your UID to the members array.');
}

seedProjects().catch(console.error);
