use 5.034001;
use ExtUtils::MakeMaker;

my ($libs, $define);
if ($^O eq 'darwin') {
    $libs   = '-lpthread';
    $define = '-D_DARWIN_C_SOURCE';
} else {
    $libs   = '-lrt -lpthread';
    $define = '-D_POSIX_C_SOURCE=200809L';
}

WriteMakefile(
    NAME              => 'Shared::Simple',
    VERSION_FROM      => 'lib/Shared/Simple.pm',
    PREREQ_PM         => {},
    ABSTRACT_FROM     => 'lib/Shared/Simple.pm',
    AUTHOR            => 'Denys Fisher <shmakins@gmail.com>',
    LICENSE           => 'perl',
    LIBS              => [$libs],
    DEFINE            => $define,
    INC               => '-I. -Isrc',
    OBJECT            => 'Simple$(OBJ_EXT) src/shared.c src/oa_hash.c',
);
