import { PrismaClient } from '@prisma/client';
import { existsSync } from 'fs';

// Cargar variables de entorno usando require (más compatible con ts-node)
const dotenv = require('dotenv');

// Intenta cargar desde la raíz del proyecto (donde se ejecuta npm run)
const cwd = process.cwd();
const rootEnvPath = `${cwd}/.env`;
const backendEnvPath = `${cwd}/backend/.env`;

if (existsSync(rootEnvPath)) {
  dotenv.config({ path: rootEnvPath });
} else if (existsSync(backendEnvPath)) {
  dotenv.config({ path: backendEnvPath });
} else {
  // Si no encuentra .env, intenta cargar desde el directorio actual
  dotenv.config();
}

const prisma = new PrismaClient();

async function main() {
  console.log('🌱 Iniciando seed de datos de prueba...');

  // 1. Crear ubicaciones
  console.log('📍 Creando ubicaciones...');
  const locationMadrid = await prisma.location.create({
    data: {
      country: 'España',
      stateProvince: 'Madrid',
      city: 'Madrid',
      postalCode: '28001',
      addressLine1: 'Calle Gran Vía, 1',
    },
  });

  const locationBarcelona = await prisma.location.create({
    data: {
      country: 'España',
      stateProvince: 'Cataluña',
      city: 'Barcelona',
      postalCode: '08001',
      addressLine1: 'Passeig de Gràcia, 100',
    },
  });

  const locationValencia = await prisma.location.create({
    data: {
      country: 'España',
      stateProvince: 'Comunidad Valenciana',
      city: 'Valencia',
      postalCode: '46001',
      addressLine1: 'Avenida del Puerto, 50',
    },
  });

  const locationRemote = await prisma.location.create({
    data: {
      country: 'España',
      stateProvince: 'Remoto',
      city: 'Remoto',
    },
  });

  // 2. Crear tipos de empleo
  console.log('💼 Creando tipos de empleo...');
  const employmentTypeFullTime = await prisma.employmentType.create({
    data: {
      code: 'FULL_TIME',
      name: 'Tiempo Completo',
      description: 'Jornada completa de 40 horas semanales',
    },
  });

  const employmentTypePartTime = await prisma.employmentType.create({
    data: {
      code: 'PART_TIME',
      name: 'Tiempo Parcial',
      description: 'Jornada parcial de 20-30 horas semanales',
    },
  });

  const employmentTypeContract = await prisma.employmentType.create({
    data: {
      code: 'CONTRACT',
      name: 'Contrato',
      description: 'Contrato temporal o por proyecto',
    },
  });

  // 3. Crear tipos de entrevista
  console.log('🎤 Creando tipos de entrevista...');
  const interviewTypeHR = await prisma.interviewType.create({
    data: {
      name: 'Entrevista HR',
      description: 'Entrevista inicial con recursos humanos',
    },
  });

  const interviewTypeTechnical = await prisma.interviewType.create({
    data: {
      name: 'Entrevista Técnica',
      description: 'Evaluación de habilidades técnicas',
    },
  });

  const interviewTypeCultural = await prisma.interviewType.create({
    data: {
      name: 'Entrevista Cultural',
      description: 'Evaluación de fit cultural y valores',
    },
  });

  const interviewTypeFinal = await prisma.interviewType.create({
    data: {
      name: 'Entrevista Final',
      description: 'Entrevista final con dirección',
    },
  });

  // 4. Crear empresas
  console.log('🏢 Creando empresas...');
  const companyTechCorp = await prisma.company.create({
    data: {
      name: 'TechCorp Solutions',
    },
  });

  const companyInnovateLab = await prisma.company.create({
    data: {
      name: 'InnovateLab',
    },
  });

  const companyDataSystems = await prisma.company.create({
    data: {
      name: 'DataSystems Pro',
    },
  });

  // 5. Crear roles
  console.log('👔 Creando roles...');
  const roleRecruiter = await prisma.role.create({
    data: {
      name: 'Reclutador',
      description: 'Responsable de reclutamiento y selección',
      department: 'Recursos Humanos',
      level: 'junior',
    },
  });

  const roleHRManager = await prisma.role.create({
    data: {
      name: 'Gerente de RH',
      description: 'Gerente del departamento de recursos humanos',
      department: 'Recursos Humanos',
      level: 'manager',
    },
  });

  const roleTechLead = await prisma.role.create({
    data: {
      name: 'Tech Lead',
      description: 'Líder técnico del equipo de desarrollo',
      department: 'Tecnología',
      level: 'senior',
    },
  });

  const roleSeniorDev = await prisma.role.create({
    data: {
      name: 'Desarrollador Senior',
      description: 'Desarrollador con experiencia avanzada',
      department: 'Tecnología',
      level: 'senior',
    },
  });

  // 6. Crear empleados
  console.log('👥 Creando empleados...');
  const employee1 = await prisma.employee.create({
    data: {
      companyId: companyTechCorp.id,
      name: 'María González',
      email: 'maria.gonzalez@techcorp.com',
      roleId: roleHRManager.id,
      isActive: true,
    },
  });

  const employee2 = await prisma.employee.create({
    data: {
      companyId: companyTechCorp.id,
      name: 'Carlos Rodríguez',
      email: 'carlos.rodriguez@techcorp.com',
      roleId: roleTechLead.id,
      isActive: true,
    },
  });

  const employee3 = await prisma.employee.create({
    data: {
      companyId: companyInnovateLab.id,
      name: 'Ana Martínez',
      email: 'ana.martinez@innovatelab.com',
      roleId: roleRecruiter.id,
      isActive: true,
    },
  });

  const employee4 = await prisma.employee.create({
    data: {
      companyId: companyDataSystems.id,
      name: 'Luis Fernández',
      email: 'luis.fernandez@datasystems.com',
      roleId: roleSeniorDev.id,
      isActive: true,
    },
  });

  // 7. Crear flujos de entrevista
  console.log('📋 Creando flujos de entrevista...');
  const flowStandard = await prisma.interviewFlow.create({
    data: {
      description: 'Flujo estándar: HR -> Técnica -> Final',
    },
  });

  const flowFastTrack = await prisma.interviewFlow.create({
    data: {
      description: 'Flujo rápido: Técnica -> Final',
    },
  });

  const flowComplete = await prisma.interviewFlow.create({
    data: {
      description: 'Flujo completo: HR -> Técnica -> Cultural -> Final',
    },
  });

  // 8. Crear pasos de entrevista
  console.log('📝 Creando pasos de entrevista...');
  const step1HR = await prisma.interviewStep.create({
    data: {
      interviewFlowId: flowStandard.id,
      interviewTypeId: interviewTypeHR.id,
      name: 'Entrevista Inicial HR',
      orderIndex: 1,
    },
  });

  const step2Technical = await prisma.interviewStep.create({
    data: {
      interviewFlowId: flowStandard.id,
      interviewTypeId: interviewTypeTechnical.id,
      name: 'Entrevista Técnica',
      orderIndex: 2,
    },
  });

  const step3Final = await prisma.interviewStep.create({
    data: {
      interviewFlowId: flowStandard.id,
      interviewTypeId: interviewTypeFinal.id,
      name: 'Entrevista Final',
      orderIndex: 3,
    },
  });

  // Flujo rápido
  const stepFast1 = await prisma.interviewStep.create({
    data: {
      interviewFlowId: flowFastTrack.id,
      interviewTypeId: interviewTypeTechnical.id,
      name: 'Entrevista Técnica',
      orderIndex: 1,
    },
  });

  const stepFast2 = await prisma.interviewStep.create({
    data: {
      interviewFlowId: flowFastTrack.id,
      interviewTypeId: interviewTypeFinal.id,
      name: 'Entrevista Final',
      orderIndex: 2,
    },
  });

  // 9. Crear candidatos
  console.log('👤 Creando candidatos...');
  const candidate1 = await prisma.candidate.create({
    data: {
      firstName: 'Juan',
      lastName: 'Pérez',
      email: 'juan.perez@email.com',
      phone: '+34 600 123 456',
      locationId: locationMadrid.id,
      address: 'Calle Mayor, 10', // Legacy
    },
  });

  const candidate2 = await prisma.candidate.create({
    data: {
      firstName: 'Laura',
      lastName: 'Sánchez',
      email: 'laura.sanchez@email.com',
      phone: '+34 611 234 567',
      locationId: locationBarcelona.id,
    },
  });

  const candidate3 = await prisma.candidate.create({
    data: {
      firstName: 'Pedro',
      lastName: 'García',
      email: 'pedro.garcia@email.com',
      phone: '+34 622 345 678',
      locationId: locationValencia.id,
    },
  });

  const candidate4 = await prisma.candidate.create({
    data: {
      firstName: 'Sofía',
      lastName: 'López',
      email: 'sofia.lopez@email.com',
      phone: '+34 633 456 789',
      locationId: locationRemote.id,
    },
  });

  const candidate5 = await prisma.candidate.create({
    data: {
      firstName: 'Miguel',
      lastName: 'Torres',
      email: 'miguel.torres@email.com',
      phone: '+34 644 567 890',
      locationId: locationMadrid.id,
    },
  });

  // 10. Crear educación de candidatos
  console.log('🎓 Creando registros de educación...');
  await prisma.education.create({
    data: {
      candidateId: candidate1.id,
      institution: 'Universidad Complutense de Madrid',
      title: 'Grado en Ingeniería Informática',
      startDate: new Date('2015-09-01'),
      endDate: new Date('2019-06-30'),
    },
  });

  await prisma.education.create({
    data: {
      candidateId: candidate2.id,
      institution: 'Universidad Politécnica de Cataluña',
      title: 'Grado en Ingeniería de Software',
      startDate: new Date('2016-09-01'),
      endDate: new Date('2020-06-30'),
    },
  });

  await prisma.education.create({
    data: {
      candidateId: candidate3.id,
      institution: 'Universidad de Valencia',
      title: 'Grado en Ciencias de la Computación',
      startDate: new Date('2014-09-01'),
      endDate: new Date('2018-06-30'),
    },
  });

  // 11. Crear experiencia laboral
  console.log('💼 Creando experiencia laboral...');
  await prisma.workExperience.create({
    data: {
      candidateId: candidate1.id,
      company: 'StartupTech',
      position: 'Desarrollador Junior',
      description: 'Desarrollo de aplicaciones web con React y Node.js',
      startDate: new Date('2019-07-01'),
      endDate: new Date('2021-12-31'),
    },
  });

  await prisma.workExperience.create({
    data: {
      candidateId: candidate1.id,
      company: 'WebSolutions',
      position: 'Desarrollador Full Stack',
      description: 'Desarrollo full stack con TypeScript, React y PostgreSQL',
      startDate: new Date('2022-01-01'),
      endDate: null, // Trabajo actual
    },
  });

  await prisma.workExperience.create({
    data: {
      candidateId: candidate2.id,
      company: 'CloudSystems',
      position: 'Desarrolladora Frontend',
      description: 'Desarrollo de interfaces con React y TypeScript',
      startDate: new Date('2020-07-01'),
      endDate: null,
    },
  });

  await prisma.workExperience.create({
    data: {
      candidateId: candidate3.id,
      company: 'DataAnalytics',
      position: 'Desarrollador Backend',
      description: 'Desarrollo de APIs REST y microservicios',
      startDate: new Date('2018-07-01'),
      endDate: new Date('2023-06-30'),
    },
  });

  // 12. Crear currículums
  console.log('📄 Creando currículums...');
  const resume1 = await prisma.resume.create({
    data: {
      candidateId: candidate1.id,
      filePath: '/uploads/resumes/juan_perez_cv_2024.pdf',
      fileType: 'application/pdf',
      uploadDate: new Date('2024-01-15'),
    },
  });

  const resume2 = await prisma.resume.create({
    data: {
      candidateId: candidate2.id,
      filePath: '/uploads/resumes/laura_sanchez_cv_2024.pdf',
      fileType: 'application/pdf',
      uploadDate: new Date('2024-02-10'),
    },
  });

  const resume3 = await prisma.resume.create({
    data: {
      candidateId: candidate3.id,
      filePath: '/uploads/resumes/pedro_garcia_cv_2024.pdf',
      fileType: 'application/pdf',
      uploadDate: new Date('2024-01-20'),
    },
  });

  const resume4 = await prisma.resume.create({
    data: {
      candidateId: candidate4.id,
      filePath: '/uploads/resumes/sofia_lopez_cv_2024.pdf',
      fileType: 'application/pdf',
      uploadDate: new Date('2024-02-05'),
    },
  });

  // 13. Crear posiciones
  console.log('💼 Creando posiciones...');
  const position1 = await prisma.position.create({
    data: {
      companyId: companyTechCorp.id,
      interviewFlowId: flowStandard.id,
      title: 'Desarrollador Full Stack Senior',
      description: 'Buscamos desarrollador full stack con experiencia en React y Node.js',
      status: 'published',
      isVisible: true,
      locationId: locationMadrid.id,
      jobDescription: 'Desarrollar y mantener aplicaciones web modernas usando tecnologías de vanguardia.',
      requirements: '5+ años de experiencia, React, Node.js, TypeScript, PostgreSQL',
      responsibilities: 'Desarrollo de features, code reviews, mentoría a juniors',
      salaryMin: 45000,
      salaryMax: 60000,
      employmentTypeId: employmentTypeFullTime.id,
      benefits: 'Seguro médico, teletrabajo flexible, formación continua',
      companyDescription: 'TechCorp Solutions es una empresa líder en desarrollo de software',
      applicationDeadline: new Date('2024-12-31'),
      contactInfo: 'rrhh@techcorp.com',
    },
  });

  const position2 = await prisma.position.create({
    data: {
      companyId: companyInnovateLab.id,
      interviewFlowId: flowFastTrack.id,
      title: 'Desarrollador Frontend',
      description: 'Desarrollador frontend especializado en React',
      status: 'published',
      isVisible: true,
      locationId: locationBarcelona.id,
      jobDescription: 'Desarrollar interfaces de usuario modernas y responsivas',
      requirements: '3+ años de experiencia, React, TypeScript, CSS',
      responsibilities: 'Desarrollo de componentes, optimización de rendimiento',
      salaryMin: 35000,
      salaryMax: 45000,
      employmentTypeId: employmentTypeFullTime.id,
      benefits: 'Teletrabajo 100%, horario flexible',
      companyDescription: 'InnovateLab es una startup innovadora en tecnología',
      applicationDeadline: new Date('2024-11-30'),
      contactInfo: 'jobs@innovatelab.com',
    },
  });

  const position3 = await prisma.position.create({
    data: {
      companyId: companyDataSystems.id,
      interviewFlowId: flowComplete.id,
      title: 'Desarrollador Backend',
      description: 'Desarrollador backend con experiencia en microservicios',
      status: 'published',
      isVisible: true,
      locationId: locationRemote.id,
      jobDescription: 'Diseñar y desarrollar APIs escalables y robustas',
      requirements: '4+ años de experiencia, Node.js, PostgreSQL, Docker',
      responsibilities: 'Arquitectura de APIs, optimización de bases de datos',
      salaryMin: 40000,
      salaryMax: 55000,
      employmentTypeId: employmentTypeFullTime.id,
      benefits: 'Remoto, equipo internacional, proyectos desafiantes',
      companyDescription: 'DataSystems Pro es especialista en sistemas de datos',
      applicationDeadline: new Date('2024-12-15'),
      contactInfo: 'careers@datasystems.com',
    },
  });

  const position4 = await prisma.position.create({
    data: {
      companyId: companyTechCorp.id,
      interviewFlowId: flowStandard.id,
      title: 'Desarrollador Full Stack Junior',
      description: 'Posición para desarrollador junior con ganas de aprender',
      status: 'draft',
      isVisible: false,
      locationId: locationValencia.id,
      jobDescription: 'Aprender y desarrollar bajo supervisión de seniors',
      requirements: 'Conocimientos básicos de JavaScript, React',
      salaryMin: 25000,
      salaryMax: 30000,
      employmentTypeId: employmentTypeFullTime.id,
      benefits: 'Formación continua, mentoría',
    },
  });

  // 14. Crear aplicaciones
  console.log('📨 Creando aplicaciones...');
  const application1 = await prisma.application.create({
    data: {
      positionId: position1.id,
      candidateId: candidate1.id,
      resumeId: resume1.id,
      applicationDate: new Date('2024-11-01'),
      status: 'reviewing',
      notes: 'Candidato con buena experiencia en tecnologías requeridas',
    },
  });

  const application2 = await prisma.application.create({
    data: {
      positionId: position1.id,
      candidateId: candidate2.id,
      resumeId: resume2.id,
      applicationDate: new Date('2024-11-05'),
      status: 'shortlisted',
      notes: 'Perfil muy interesante, experiencia destacada',
    },
  });

  const application3 = await prisma.application.create({
    data: {
      positionId: position2.id,
      candidateId: candidate2.id,
      resumeId: resume2.id,
      applicationDate: new Date('2024-11-10'),
      status: 'pending',
    },
  });

  const application4 = await prisma.application.create({
    data: {
      positionId: position3.id,
      candidateId: candidate3.id,
      resumeId: resume3.id,
      applicationDate: new Date('2024-11-08'),
      status: 'reviewing',
    },
  });

  const application5 = await prisma.application.create({
    data: {
      positionId: position1.id,
      candidateId: candidate4.id,
      resumeId: resume4.id,
      applicationDate: new Date('2024-11-12'),
      status: 'rejected',
      notes: 'No cumple con los años de experiencia requeridos',
    },
  });

  // 15. Crear entrevistas
  console.log('🎤 Creando entrevistas...');
  await prisma.interview.create({
    data: {
      applicationId: application1.id,
      interviewStepId: step1HR.id,
      employeeId: employee1.id,
      interviewDate: new Date('2024-11-15T10:00:00Z'),
      result: 'passed',
      score: 85,
      notes: 'Buena comunicación, motivación alta',
    },
  });

  await prisma.interview.create({
    data: {
      applicationId: application1.id,
      interviewStepId: step2Technical.id,
      employeeId: employee2.id,
      interviewDate: new Date('2024-11-20T14:00:00Z'),
      result: 'passed',
      score: 90,
      notes: 'Excelente conocimiento técnico, resolvió todos los problemas',
    },
  });

  await prisma.interview.create({
    data: {
      applicationId: application2.id,
      interviewStepId: step1HR.id,
      employeeId: employee1.id,
      interviewDate: new Date('2024-11-18T11:00:00Z'),
      result: 'passed',
      score: 92,
      notes: 'Perfil muy completo, excelente fit cultural',
    },
  });

  await prisma.interview.create({
    data: {
      applicationId: application2.id,
      interviewStepId: step2Technical.id,
      employeeId: employee2.id,
      interviewDate: new Date('2024-11-22T15:00:00Z'),
      result: 'pending',
      score: null,
      notes: 'Entrevista programada',
    },
  });

  await prisma.interview.create({
    data: {
      applicationId: application4.id,
      interviewStepId: step1HR.id,
      employeeId: employee3.id,
      interviewDate: new Date('2024-11-25T10:00:00Z'),
      result: 'pending',
      score: null,
    },
  });

  await prisma.interview.create({
    data: {
      applicationId: application5.id,
      interviewStepId: step1HR.id,
      employeeId: employee1.id,
      interviewDate: new Date('2024-11-14T09:00:00Z'),
      result: 'failed',
      score: 45,
      notes: 'No cumple con los requisitos mínimos',
    },
  });

  console.log('✅ Seed completado exitosamente!');
  console.log('\n📊 Resumen de datos creados:');
  console.log(`   - Ubicaciones: 4`);
  console.log(`   - Tipos de empleo: 3`);
  console.log(`   - Tipos de entrevista: 4`);
  console.log(`   - Empresas: 3`);
  console.log(`   - Roles: 4`);
  console.log(`   - Empleados: 4`);
  console.log(`   - Flujos de entrevista: 3`);
  console.log(`   - Pasos de entrevista: 5`);
  console.log(`   - Candidatos: 5`);
  console.log(`   - Registros de educación: 3`);
  console.log(`   - Experiencias laborales: 4`);
  console.log(`   - Currículums: 4`);
  console.log(`   - Posiciones: 4`);
  console.log(`   - Aplicaciones: 5`);
  console.log(`   - Entrevistas: 6`);
}

main()
  .catch((e) => {
    console.error('❌ Error durante el seed:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });

