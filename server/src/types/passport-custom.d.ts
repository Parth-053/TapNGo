declare module 'passport-custom' {
  import { Request } from 'express';
  import { Strategy as PassportStrategy } from 'passport-strategy';

  export type VerifyCallback = (
    error: Error | null,
    user?: unknown,
    info?: unknown,
  ) => void;

  export type VerifyFunction = (
    request: Request,
    done: VerifyCallback,
  ) => void | Promise<void>;

  export class Strategy extends PassportStrategy {
    constructor(verify: VerifyFunction);
    name: string;
  }
}
