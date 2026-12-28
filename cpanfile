requires 'perl', '5.036';

on 'test' => sub {
    requires 'Test::More';
    requires 'Test2::Plugin::NoWarnings';
};
