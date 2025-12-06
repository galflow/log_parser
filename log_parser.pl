

use strict;
use warnings;

# Эмуляция данных лога (в реальности чтение из файла)
my @log_data = (
    '192.168.1.1 - - [10/Oct/2023:13:55:36] "GET /index.html HTTP/1.1" 200 2326',
    '192.168.1.5 - - [10/Oct/2023:13:55:38] "POST /login.php HTTP/1.1" 403 150',
    '192.168.1.1 - - [10/Oct/2023:13:56:01] "GET /image.png HTTP/1.1" 200 4500',
    '10.0.0.2 - - [10/Oct/2023:14:00:15] "GET /about HTTP/1.1" 404 400',
    '192.168.1.1 - - [10/Oct/2023:14:01:22] "GET /contact HTTP/1.1" 200 1200',
    'malformed line here parsing should skip',
);

my %ip_counts;
my %status_counts;
my $total_bytes = 0;

print "Starting Log Analysis...\n\n";

# Регулярное выражение для формата Common Log Format (CLF)
my $log_pattern = qr/^(\S+) \S+ \S+ \[.*?\] ".*?" (\d{3}) (\d+|-)/;

foreach my $line (@log_data) {
    chomp $line;
    
    if ($line =~ $log_pattern) {
        my $ip = $1;
        my $status = $2;
        my $bytes = $3;
        
        # Подсчет запросов с IP
        $ip_counts{$ip}++;
        
        # Подсчет статус кодов
        $status_counts{$status}++;
        
        # Подсчет трафика (если '-' то 0)
        $total_bytes += ($bytes eq '-' ? 0 : $bytes);
    }
}

# Вывод результатов
print "=== Report ===\n";
print "Total Traffic: " . ($total_bytes / 1024) . " KB\n\n";

print "Top IPs:\n";
foreach my $ip (sort { $ip_counts{$b} <=> $ip_counts{$a} } keys %ip_counts) {
    print "  $ip: $ip_counts{$ip} requests\n";
}

print "\nStatus Codes:\n";
foreach my $code (sort keys %status_counts) {
    print "  $code: $status_counts{$code} times\n";
}
