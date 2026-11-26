import { describe, expect, it } from 'vitest';
import { ConfigError, loadConfig } from '../../src/infrastructure/config/config.js';

describe('loadConfig', () => {
  it('aplica valores por defecto seguros', () => {
    const config = loadConfig({});
    expect(config).toMatchObject({ env: 'production', port: 8080, logLevel: 'info' });
    expect(config.service.cloud).toBe('local');
    expect(Object.isFrozen(config)).toBe(true);
  });

  it('lee y convierte variables', () => {
    const config = loadConfig({
      PORT: '3000',
      CLOUD_PROVIDER: 'aws',
      DEPLOY_ENV: 'prod',
      SERVICE_VERSION: '1.2.3',
    });
    expect(config.port).toBe(3000);
    expect(config.service).toMatchObject({ cloud: 'aws', deployEnv: 'prod', version: '1.2.3' });
  });

  it('falla rápido con configuración inválida', () => {
    expect(() => loadConfig({ PORT: 'abc', CLOUD_PROVIDER: 'gcp' })).toThrow(ConfigError);
  });
});
