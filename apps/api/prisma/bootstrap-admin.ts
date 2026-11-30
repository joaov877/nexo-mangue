import 'dotenv/config';
import { PrismaClient, Role } from '@prisma/client';
import * as bcrypt from 'bcryptjs';

const prisma = new PrismaClient();

async function main() {
  const email = process.env.ADMIN_EMAIL?.trim().toLowerCase();
  const password = process.env.ADMIN_PASSWORD;
  const name = process.env.ADMIN_NAME?.trim() || 'Administrador Nexo Mangue';

  if (!email || !password) {
    throw new Error('Defina ADMIN_EMAIL e ADMIN_PASSWORD no ambiente antes de executar.');
  }
  if (password.length < 14) {
    throw new Error('ADMIN_PASSWORD deve ter pelo menos 14 caracteres.');
  }

  const passwordHash = await bcrypt.hash(password, 12);
  const existing = await prisma.user.findUnique({ where: { email } });

  if (existing && existing.role !== Role.ADMIN) {
    throw new Error('Esse e-mail já pertence a uma conta não administrativa; nenhum dado foi alterado.');
  }

  await prisma.user.upsert({
    where: { email },
    update: { name, passwordHash, role: Role.ADMIN },
    create: { email, name, passwordHash, role: Role.ADMIN, consentAt: new Date() },
  });

  console.log('Conta administrativa provisionada/atualizada:', email);
}

main()
  .catch((error) => {
    console.error(error instanceof Error ? error.message : 'Falha ao provisionar administrador');
    process.exitCode = 1;
  })
  .finally(async () => prisma.$disconnect());
