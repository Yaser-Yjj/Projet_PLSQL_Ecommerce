#!/usr/bin/env node

/**
 * Master Script Runner for Oracle Database Setup
 * Executes all SQL scripts in the correct order using Node.js oracledb
 */

const fs = require('fs');
const path = require('path');

// Resolve oracledb from backend's node_modules
let oracledb;
try {
  oracledb = require('oracledb');
} catch (e) {
  try {
    const backendNodeModulesPath = path.join(__dirname, '..', 'web-api', 'backend', 'node_modules', 'oracledb');
    oracledb = require(backendNodeModulesPath);
  } catch (e2) {
    console.error('❌ Cannot find oracledb module. Please install it in V1/web-api/backend directory with: npm install oracledb');
    process.exit(1);
  }
}

// Configuration
const SCRIPTS_DIR = __dirname;
const SCRIPTS_ORDER = [
  '00_setup.sql',
  '01_tables.sql',
  '02_sequences.sql',
  '03_views.sql',
  '04_indexes.sql',
  '06_procedures.sql',
  '07_functions.sql',
  '08_triggers.sql',
  '09_packages.sql',
  '10_users_roles.sql',
  '11_data_test.sql',
  '12_explain_plan.sql'
];

// Oracle Connection Config
const dbConfig = {
  user: 'admin_ecommerce',
  password: 'admin_ecommerce',
  connectString: 'localhost:1521/ORCL'
};

let connection;

async function readSqlFile(filePath) {
  try {
    return fs.readFileSync(filePath, 'utf8');
  } catch (error) {
    console.error(`❌ Error reading file ${filePath}:`, error.message);
    throw error;
  }
}

async function executeSqlScript(scriptPath, scriptName) {
  try {
    const sql = await readSqlFile(scriptPath);
    
    // Split script into individual statements (separated by /)
    const statements = sql
      .split(/\/\s*$|\/\s*\n/m)
      .map(stmt => stmt.trim())
      .filter(stmt => stmt.length > 0 && !stmt.startsWith('--') && !stmt.startsWith('/*'));

    console.log(`\n📋 Executing: ${scriptName}`);
    console.log(`   Found ${statements.length} statements`);

    let successCount = 0;
    let errorCount = 0;

    for (let i = 0; i < statements.length; i++) {
      const statement = statements[i];
      
      // Skip empty statements and comments
      if (statement.trim().length === 0) continue;

      try {
        await connection.execute(statement);
        successCount++;
        if (i < 5 || i === statements.length - 1) {
          console.log(`   ✓ Statement ${i + 1} executed`);
        }
      } catch (error) {
        // Some errors are expected (object already exists, etc.)
        if (error.message.includes('already exists') || 
            error.message.includes('ORA-00955') ||
            error.message.includes('ORA-01430') ||
            error.message.includes('ORA-02289')) {
          console.log(`   ⚠ Statement ${i + 1} skipped (object already exists)`);
          successCount++;
        } else {
          console.error(`   ❌ Statement ${i + 1} failed:`, error.message.substring(0, 100));
          errorCount++;
        }
      }
    }

    console.log(`   ✅ ${scriptName} completed: ${successCount} successful, ${errorCount} errors`);
    return errorCount === 0;

  } catch (error) {
    console.error(`❌ Error executing ${scriptName}:`, error.message);
    return false;
  }
}

async function main() {
  try {
    console.log('🚀 Oracle Database Setup Script Runner');
    console.log('=====================================\n');

    // Connect to Oracle
    console.log('🔌 Connecting to Oracle database...');
    connection = await oracledb.getConnection(dbConfig);
    console.log('✅ Connected successfully!\n');

    // Execute scripts in order
    let totalSuccess = 0;
    let totalFailed = 0;

    for (const script of SCRIPTS_ORDER) {
      const scriptPath = path.join(SCRIPTS_DIR, script);
      
      if (!fs.existsSync(scriptPath)) {
        console.warn(`⚠️  Script not found: ${script}`);
        continue;
      }

      const success = await executeSqlScript(scriptPath, script);
      if (success) {
        totalSuccess++;
      } else {
        totalFailed++;
      }

      // Commit changes after each script
      await connection.commit();
    }

    // Final summary
    console.log('\n📊 Execution Summary');
    console.log('====================');
    console.log(`✅ Scripts executed successfully: ${totalSuccess}`);
    console.log(`❌ Scripts with errors: ${totalFailed}`);
    console.log(`Total scripts: ${SCRIPTS_ORDER.length}`);

    if (totalFailed === 0) {
      console.log('\n🎉 All database scripts executed successfully!');
      console.log('\n📝 Next Steps:');
      console.log('   1. Verify data in dashboard: http://localhost:3000');
      console.log('   2. Test API endpoints: http://localhost:5000/api/health');
      console.log('   3. Query sample data: SELECT COUNT(*) FROM PRODUITS;');
    }

  } catch (error) {
    console.error('❌ Fatal error:', error.message);
    process.exit(1);
  } finally {
    if (connection) {
      try {
        await connection.close();
        console.log('\n🔌 Database connection closed');
      } catch (error) {
        console.error('Error closing connection:', error.message);
      }
    }
  }
}

// Run the script
main().catch(error => {
  console.error('Unhandled error:', error);
  process.exit(1);
});
