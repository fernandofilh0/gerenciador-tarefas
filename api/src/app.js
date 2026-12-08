'use strict';

/**
 * API REST de tarefas.
 *
 * - Sem dependências externas: usa apenas o módulo nativo "node:http" (Node >= 18).
 * - Os dados ficam em memória: ao reiniciar o servidor, voltam ao estado inicial.
 * - Respostas de erro sempre no formato { "erro": "mensagem" }.
 */

const http = require('node:http');

class ErroHttp extends Error {
  constructor(status, mensagem) {
    super(mensagem);
    this.status = status;
  }
}

const LIMITE_CORPO = 1024 * 1024; // 1 MB

const CABECALHOS_CORS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, Authorization',
};

function criarServidor({ log = false } = {}) {
  let tarefas = [
    { id: 1, titulo: 'Estudar Flutter', descricao: 'Revisar widgets, estado e navegação', concluida: false },
    { id: 2, titulo: 'Implementar a API REST', descricao: 'CRUD de tarefas com Node.js', concluida: true },
    { id: 3, titulo: 'Escrever o README', descricao: '', concluida: false },
  ];
  let proximoId = 4;

  function responder(res, status, corpo) {
    if (corpo === undefined) {
      res.writeHead(status, CABECALHOS_CORS);
      res.end();
      return;
    }
    const json = JSON.stringify(corpo);
    res.writeHead(status, {
      ...CABECALHOS_CORS,
      'Content-Type': 'application/json; charset=utf-8',
      'Content-Length': Buffer.byteLength(json),
    });
    res.end(json);
  }

  function lerCorpo(req) {
    return new Promise((resolve, reject) => {
      const partes = [];
      let tamanho = 0;
      let excedeu = false;

      req.on('data', (parte) => {
        if (excedeu) return;
        tamanho += parte.length;
        if (tamanho > LIMITE_CORPO) {
          excedeu = true;
          return;
        }
        partes.push(parte);
      });

      req.on('end', () => {
        if (excedeu) return reject(new ErroHttp(413, 'Corpo da requisição grande demais.'));
        const texto = Buffer.concat(partes).toString('utf8');
        if (!texto) return resolve({});
        try {
          const dados = JSON.parse(texto);
          if (dados === null || typeof dados !== 'object' || Array.isArray(dados)) {
            return reject(new ErroHttp(400, 'O corpo da requisição deve ser um objeto JSON.'));
          }
          resolve(dados);
        } catch {
          reject(new ErroHttp(400, 'JSON inválido.'));
        }
      });

      req.on('error', reject);
    });
  }

  /** Valida o corpo e devolve os dados normalizados. `idAtual` é ignorado na checagem de duplicidade. */
  function validar(corpo, idAtual) {
    const titulo = typeof corpo.titulo === 'string' ? corpo.titulo.trim() : '';
    if (titulo.length < 3 || titulo.length > 100) {
      throw new ErroHttp(400, 'O título é obrigatório e deve ter entre 3 e 100 caracteres.');
    }

    const descricao = corpo.descricao === undefined || corpo.descricao === null ? '' : corpo.descricao;
    if (typeof descricao !== 'string' || descricao.trim().length > 500) {
      throw new ErroHttp(400, 'A descrição deve ser um texto com até 500 caracteres.');
    }

    const concluida = corpo.concluida === undefined ? false : corpo.concluida;
    if (typeof concluida !== 'boolean') {
      throw new ErroHttp(400, 'O campo "concluida" deve ser verdadeiro ou falso.');
    }

    const duplicada = tarefas.some(
      (t) => t.id !== idAtual && t.titulo.toLowerCase() === titulo.toLowerCase(),
    );
    if (duplicada) throw new ErroHttp(409, 'Já existe uma tarefa com esse título.');

    return { titulo, descricao: descricao.trim(), concluida };
  }

  async function tratar(req, res) {
    const { pathname } = new URL(req.url, 'http://localhost');
    const rota = pathname.replace(/\/+$/, '') || '/';

    if (req.method === 'OPTIONS') return responder(res, 204);
    if (rota === '/health' && req.method === 'GET') return responder(res, 200, { status: 'ok' });

    // /tarefas
    if (rota === '/tarefas') {
      if (req.method === 'GET') return responder(res, 200, tarefas);
      if (req.method === 'POST') {
        const dados = validar(await lerCorpo(req), null);
        const nova = { id: proximoId++, ...dados };
        tarefas.push(nova);
        return responder(res, 201, nova);
      }
      throw new ErroHttp(405, 'Método não permitido.');
    }

    // /tarefas/:id
    const item = rota.match(/^\/tarefas\/(\d+)$/);
    if (item) {
      const id = Number(item[1]);
      const indice = tarefas.findIndex((t) => t.id === id);
      if (indice === -1) throw new ErroHttp(404, 'Tarefa não encontrada.');

      if (req.method === 'GET') return responder(res, 200, tarefas[indice]);
      if (req.method === 'PUT') {
        const dados = validar(await lerCorpo(req), id);
        tarefas[indice] = { id, ...dados };
        return responder(res, 200, tarefas[indice]);
      }
      if (req.method === 'DELETE') {
        tarefas = tarefas.filter((t) => t.id !== id);
        return responder(res, 204);
      }
      throw new ErroHttp(405, 'Método não permitido.');
    }

    throw new ErroHttp(404, 'Rota não encontrada.');
  }

  return http.createServer((req, res) => {
    if (log) {
      res.on('finish', () => console.log(`${req.method} ${req.url} -> ${res.statusCode}`));
    }
    tratar(req, res).catch((erro) => {
      if (erro instanceof ErroHttp) return responder(res, erro.status, { erro: erro.message });
      console.error(erro);
      responder(res, 500, { erro: 'Erro interno do servidor.' });
    });
  });
}

module.exports = { criarServidor };
