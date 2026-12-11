<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;

class ProjectInitialize extends Command
{
    protected $signature = 'project:init';

    protected $description = 'Safe project initialization';

    public function handle(): int
    {
        $this->warn(
            'Automatic project initialization is disabled.'
        );

        $this->info(
            'Existing database data will be preserved.'
        );

        $this->info(
            'Run migrations and seeders separately when required.'
        );

        return self::FAILURE;
    }
}
