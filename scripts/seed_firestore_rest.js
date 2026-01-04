#!/usr/bin/env node
// Script para inicializar proyectos de ejemplo en Firestore usando REST API

const https = require('https');

const PROJECT_ID = 'notas-90ba5';
const BASE_URL = `https://firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)/documents`;

const projects = [
  {
    id: 'devstack-app',
    name: { stringValue: 'DevStack App' },
    description: { stringValue: 'Aplicación principal de gestión de tareas' },
    members: { arrayValue: { values: [{ stringValue: 'demo-user-id' }] } },
    sprintDurationDays: { integerValue: 14 },
    velocityHistory: { arrayValue: { values: [] } },
    createdAt: { timestampValue: new Date().toISOString() }
  },
  {
    id: 'backend-api',
    name: { stringValue: 'Backend API' },
    description: { stringValue: 'API REST con Node.js y Express' },
    members: { arrayValue: { values: [{ stringValue: 'demo-user-id' }] } },
    sprintDurationDays: { integerValue: 14 },
    velocityHistory: { arrayValue: { values: [] } },
    createdAt: { timestampValue: new Date(Date.now() - 7 * 24 * 60 * 60 * 1000).toISOString() }
  }
];

async function createDocument(collection, documentId, data) {
  const url = `${BASE_URL}/${collection}?documentId=${documentId}`;
  
  const postData = JSON.stringify({ fields: data });
  
  return new Promise((resolve, reject) => {
    const req = https.request(url, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Content-Length': Buffer.byteLength(postData)
      }
    }, (res) => {
      let body = '';
      res.on('data', chunk => body += chunk);
      res.on('end', () => {
        if (res.statusCode >= 200 && res.statusCode < 300) {
          resolve(JSON.parse(body));
        } else {
          reject(new Error(`HTTP ${res.statusCode}: ${body}`));
        }
      });
    });
    
    req.on('error', reject);
    req.write(postData);
    req.end();
  });
}

async function seedProjects() {
  console.log('Creating sample projects in Firestore...\n');
  
  for (const project of projects) {
    try {
      const { id, ...fields } = project;
      await createDocument('projects', id, fields);
      console.log(`✓ Created project: ${project.name.stringValue} (${project.id})`);
    } catch (error) {
      console.log(`Note: ${project.name.stringValue} may already exist (${error.message})`);
    }
  }
  
  console.log('\n✓ Done! Projects seeded.');
  console.log('\nTo add your user as a member after logging in, update the members array');
  console.log('in each project document with your actual user ID.');
}

seedProjects().catch(console.error);
