
'use strict';

const { criarServidor } = require('./src/app');

const PORTA = Number(process.env.PORT) || 3000;

criarServidor({ log: true }).listen(PORTA, '0.0.0.0', () => {
  console.log(`API de tarefas em execução na porta ${PORTA}`);
});
