<?php
use Illuminate\Console\Command;
use App\Models\MaintenanceRequest;
use Illuminate\Support\Facades\Storage;

class MigratePhotosToBlob extends Command
{
    protected $signature = 'migrate:photos-to-blob';
    protected $description = 'Convert stored photo files to blob and store in DB';

    public function handle()
    {
        $requests = MaintenanceRequest::whereNotNull('photo_path')->get();

        foreach ($requests as $request) {
            $path = storage_path('app/public/' . $request->photo_path);
            if (file_exists($path)) {
                $request->photo_blob = file_get_contents($path);
                $request->save();

                $this->info("Migrated: {$request->id}");
            } else {
                $this->warn("File not found: $path");
            }
        }

        $this->info("Migration completed.");
    }
}
