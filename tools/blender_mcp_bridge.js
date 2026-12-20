#!/usr/bin/env node
// Minimal MCP (stdio) server that talks to the "MCP for Blender" add-on socket (localhost:9876).
// No dependencies: JSON-RPC over newline-delimited stdio, JSON over TCP to Blender.
'use strict';
const net = require('net');
const fs = require('fs');
const os = require('os');
const path = require('path');

const HOST = process.env.BLENDER_HOST || '127.0.0.1';
const PORT = parseInt(process.env.BLENDER_PORT || '9876', 10);

function blender(type, params = {}, timeoutMs = 180000) {
  return new Promise((resolve, reject) => {
    const sock = net.createConnection({ host: HOST, port: PORT });
    let buf = '';
    const timer = setTimeout(() => { sock.destroy(); reject(new Error('Blender did not answer in time')); }, timeoutMs);
    sock.on('connect', () => sock.write(JSON.stringify({ type, params })));
    sock.on('data', (d) => {
      buf += d.toString('utf8');
      try {
        const res = JSON.parse(buf);
        clearTimeout(timer);
        sock.end();
        if (res.status === 'error') reject(new Error(res.message || 'Blender error'));
        else resolve(res.result);
      } catch (_) { /* incomplete, wait for more */ }
    });
    sock.on('error', (e) => {
      clearTimeout(timer);
      reject(new Error(`Cannot reach Blender on ${HOST}:${PORT} - in Blender press N, tab "MCP", click Connect. (${e.message})`));
    });
  });
}

const TOOLS = [
  {
    name: 'execute_blender_code',
    description: 'Run Python (bpy) code inside the open Blender. print() output is returned.',
    inputSchema: { type: 'object', properties: { code: { type: 'string' } }, required: ['code'] },
  },
  {
    name: 'get_scene_info',
    description: 'Summary of the current Blender scene (objects, materials).',
    inputSchema: { type: 'object', properties: {} },
  },
  {
    name: 'get_object_info',
    description: 'Details of one object by name.',
    inputSchema: { type: 'object', properties: { name: { type: 'string' } }, required: ['name'] },
  },
  {
    name: 'get_viewport_screenshot',
    description: 'Screenshot of the Blender 3D viewport as an image.',
    inputSchema: { type: 'object', properties: { max_size: { type: 'number', default: 1000 } } },
  },
];

async function callTool(name, args) {
  if (name === 'execute_blender_code') {
    const r = await blender('execute_code', { code: args.code });
    return [{ type: 'text', text: (r && r.result) || '(executed, no output)' }];
  }
  if (name === 'get_scene_info') {
    return [{ type: 'text', text: JSON.stringify(await blender('get_scene_info'), null, 1) }];
  }
  if (name === 'get_object_info') {
    return [{ type: 'text', text: JSON.stringify(await blender('get_object_info', { name: args.name }), null, 1) }];
  }
  if (name === 'get_viewport_screenshot') {
    const file = path.join(os.tmpdir(), `blender_shot_${process.pid}_${Date.now()}.png`);
    await blender('get_viewport_screenshot', { max_size: args.max_size || 1000, filepath: file, format: 'png' });
    const data = fs.readFileSync(file).toString('base64');
    fs.unlink(file, () => {});
    return [{ type: 'image', data, mimeType: 'image/png' }];
  }
  throw new Error(`Unknown tool ${name}`);
}

function send(msg) { process.stdout.write(JSON.stringify(msg) + '\n'); }

async function handle(msg) {
  const { id, method, params } = msg;
  if (id === undefined) return; // notification
  try {
    if (method === 'initialize') {
      return send({ jsonrpc: '2.0', id, result: {
        protocolVersion: (params && params.protocolVersion) || '2024-11-05',
        capabilities: { tools: {} },
        serverInfo: { name: 'blender-bridge', version: '1.0.0' },
      } });
    }
    if (method === 'tools/list') return send({ jsonrpc: '2.0', id, result: { tools: TOOLS } });
    if (method === 'tools/call') {
      try {
        const content = await callTool(params.name, params.arguments || {});
        return send({ jsonrpc: '2.0', id, result: { content } });
      } catch (e) {
        return send({ jsonrpc: '2.0', id, result: { content: [{ type: 'text', text: String(e.message || e) }], isError: true } });
      }
    }
    if (method === 'ping') return send({ jsonrpc: '2.0', id, result: {} });
    send({ jsonrpc: '2.0', id, error: { code: -32601, message: `Method not found: ${method}` } });
  } catch (e) {
    send({ jsonrpc: '2.0', id, error: { code: -32603, message: String(e.message || e) } });
  }
}

let inBuf = '';
process.stdin.on('data', (d) => {
  inBuf += d.toString('utf8');
  let nl;
  while ((nl = inBuf.indexOf('\n')) >= 0) {
    const line = inBuf.slice(0, nl).trim();
    inBuf = inBuf.slice(nl + 1);
    if (!line) continue;
    try { handle(JSON.parse(line)); } catch (_) { /* ignore malformed */ }
  }
});
