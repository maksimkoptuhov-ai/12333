"""Run against the freshly seeded database as owner. All trial changes are rolled back."""
import subprocess,os

def run(sql,role='postgres',error=None):
    cmd=['psql','-U',role,'-XAtq','-v','ON_ERROR_STOP=1','-v','VERBOSITY=verbose']
    result=subprocess.run(cmd,input=f'BEGIN; {sql}; ROLLBACK;',
        capture_output=True,encoding='utf8',env={**os.environ,'PGCLIENTENCODING':'UTF8'})
    if error:
        assert result.returncode and error in result.stderr, result.stderr
    else:
        assert not result.returncode,result.stderr
    print(role,sql,'=>',error or result.stdout.strip() or 'OK')

run('SELECT count(*) FROM velo.tickets','velo_reader')
run('UPDATE velo.jobs SET agent_id=3 WHERE job_id=66','velo_reader','42501')
run('UPDATE velo.jobs SET agent_id=3 WHERE job_id=66','velo_operator')
run('DELETE FROM velo.jobs WHERE job_id=66','velo_operator','42501')
run('UPDATE velo.bikes SET model=DEFAULT','velo_operator','42501')
run("UPDATE velo.jobs SET state='bad' WHERE job_id=66",error='23514')
run('UPDATE velo.jobs SET agent_id=999 WHERE job_id=66',error='23503')
run('UPDATE velo.jobs SET bike_id=1 WHERE job_id=66',error='23505')
run('UPDATE velo.jobs SET state=\'closed\' WHERE job_id=66',error='23514')
run('UPDATE velo.lines SET qty=11 WHERE job_id=1',error='23514')
run('SELECT count(*),sum(total) FROM velo.tickets')


