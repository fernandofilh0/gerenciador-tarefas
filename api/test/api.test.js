'use strict';

const { test } = require('node:test');
const assert = require('node:assert/strict');
const { criarServidor } = require('../src/app');

/** Sobe uma instância isolada da API em uma porta livre. */
async function iniciar(t) {
  const servidor = criarServidor();
  await new Promise((resolve) => servidor.listen(0, resolve));
  const base = `http://localhost:${servidor.address().port}`;
  t.after(() => {
    servidor.closeAllConnections?.();
    return new Promise((resolve) => servidor.close(resolve));
  });

  const chamar = async (rota, { metodo = 'GET', corpo, bruto } = {}) => {
    const temCorpo = corpo !== undefined || bruto !== undefined;
    const resposta = await fetch(base + rota, {
      method: metodo,
      headers: temCorpo ? { 'Content-Type': 'application/json' } : {},
      body: bruto !== undefined ? bruto : corpo !== undefined ? JSON.stringify(corpo) : undefined,
    });
    const texto = await resposta.text();
    return { status: resposta.status, cabecalhos: resposta.headers, corpo: texto ? JSON.parse(texto) : null };
  };
  return { chamar };
}

test('GET /tarefas devolve a lista inicial', async (t) => {
  const { chamar } = await iniciar(t);
  const r = await chamar('/tarefas');
  assert.equal(r.status, 200);
  assert.equal(r.corpo.length, 3);
});

test('POST /tarefas cria uma tarefa (201) e normaliza os campos', async (t) => {
  const { chamar } = await iniciar(t);
  const r = await chamar('/tarefas', { metodo: 'POST', corpo: { titulo: '  Nova tarefa  ', descricao: ' detalhe ' } });
  assert.equal(r.status, 201);
  assert.deepEqual(r.corpo, { id: 4, titulo: 'Nova tarefa', descricao: 'detalhe', concluida: false });
  assert.equal((await chamar('/tarefas')).corpo.length, 4);
});

test('POST /tarefas rejeita dados inválidos (400)', async (t) => {
  const { chamar } = await iniciar(t);
  const invalidos = [{}, { titulo: 'ab' }, { titulo: 'x'.repeat(101) }, { titulo: 'Válida', concluida: 'sim' }, { titulo: 'Válida', descricao: 42 }];
  for (const corpo of invalidos) {
    const r = await chamar('/tarefas', { metodo: 'POST', corpo });
    assert.equal(r.status, 400, JSON.stringify(corpo));
    assert.ok(r.corpo.erro);
  }
});

test('POST /tarefas rejeita título duplicado, sem diferenciar maiúsculas (409)', async (t) => {
  const { chamar } = await iniciar(t);
  const r = await chamar('/tarefas', { metodo: 'POST', corpo: { titulo: 'estudar flutter' } });
  assert.equal(r.status, 409);
});

test('JSON inválido e corpo que não é objeto retornam 400', async (t) => {
  const { chamar } = await iniciar(t);
  assert.equal((await chamar('/tarefas', { metodo: 'POST', bruto: '{quebrado' })).status, 400);
  assert.equal((await chamar('/tarefas', { metodo: 'POST', bruto: '[1,2]' })).status, 400);
});

test('GET /tarefas/:id devolve 200 ou 404', async (t) => {
  const { chamar } = await iniciar(t);
  assert.equal((await chamar('/tarefas/1')).corpo.titulo, 'Estudar Flutter');
  assert.equal((await chamar('/tarefas/999')).status, 404);
});

test('PUT /tarefas/:id atualiza, valida duplicidade e trata 404', async (t) => {
  const { chamar } = await iniciar(t);
  const ok = await chamar('/tarefas/3', { metodo: 'PUT', corpo: { titulo: 'README pronto', descricao: '', concluida: true } });
  assert.equal(ok.status, 200);
  assert.deepEqual(ok.corpo, { id: 3, titulo: 'README pronto', descricao: '', concluida: true });

  const mesmoTitulo = await chamar('/tarefas/3', { metodo: 'PUT', corpo: { titulo: 'README pronto', concluida: false } });
  assert.equal(mesmoTitulo.status, 200, 'manter o próprio título é permitido');

  const duplicado = await chamar('/tarefas/3', { metodo: 'PUT', corpo: { titulo: 'Estudar Flutter' } });
  assert.equal(duplicado.status, 409);

  assert.equal((await chamar('/tarefas/999', { metodo: 'PUT', corpo: { titulo: 'Qualquer' } })).status, 404);
});

test('DELETE /tarefas/:id remove (204) e depois retorna 404', async (t) => {
  const { chamar } = await iniciar(t);
  assert.equal((await chamar('/tarefas/2', { metodo: 'DELETE' })).status, 204);
  assert.equal((await chamar('/tarefas/2')).status, 404);
  assert.equal((await chamar('/tarefas/2', { metodo: 'DELETE' })).status, 404);
  assert.equal((await chamar('/tarefas')).corpo.length, 2);
});

test('CORS: preflight OPTIONS responde 204 com os cabeçalhos', async (t) => {
  const { chamar } = await iniciar(t);
  const r = await chamar('/tarefas', { metodo: 'OPTIONS' });
  assert.equal(r.status, 204);
  assert.equal(r.cabecalhos.get('access-control-allow-origin'), '*');
  assert.match(r.cabecalhos.get('access-control-allow-methods'), /PUT/);
});

test('rota inexistente, método não permitido e health', async (t) => {
  const { chamar } = await iniciar(t);
  assert.equal((await chamar('/nada')).status, 404);
  assert.equal((await chamar('/tarefas', { metodo: 'DELETE' })).status, 405);
  assert.equal((await chamar('/health')).corpo.status, 'ok');
});
