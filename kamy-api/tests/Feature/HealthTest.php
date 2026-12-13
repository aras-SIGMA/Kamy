<?php

namespace Tests\Feature;

use Tests\TestCase;

class HealthTest extends TestCase
{
    public function test_health_endpoint_returns_ok_status(): void
    {
        $response = $this->getJson('/api/health');

        $response->assertOk()->assertJson(['status' => 'ok']);
    }

    public function test_health_endpoint_allows_local_browser_origin(): void
    {
        $response = $this->getJson('/api/health', ['Origin' => 'http://localhost:5173']);

        $response->assertOk()->assertHeader('Access-Control-Allow-Origin', 'http://localhost:5173');
    }

    public function test_health_endpoint_does_not_allow_foreign_origin(): void
    {
        $response = $this->getJson('/api/health', ['Origin' => 'https://example.com']);

        $response->assertOk()->assertHeaderMissing('Access-Control-Allow-Origin');
    }
}
